#include <memory>
#include <vulkan/vulkan.hpp>
#include <SDL3/SDL.h>
#include <SDL3/SDL_vulkan.h>

#include <glm/glm.hpp>

#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <vulkan/vulkan_funcs.hpp>
#include "SDL3/SDL_error.h"
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <exception>
#include <iterator>
#include <limits>
#include <string>
#include <vector>
//#include <vulkan/vulkan_core.h>
#include <vulkan/vulkan_enums.hpp>
#include <vulkan/vulkan_handles.hpp>
#include <vulkan/vulkan_structs.hpp>
#include "SDL3/SDL_events.h"
#include "SDL3/SDL_init.h"
#include "SDL3/SDL_keycode.h"
#include "SDL3/SDL_log.h"
#include "SDL3/SDL_video.h"
#include <meshoptimizer.h>
#include <tiny_gltf.h>
#define VMA_IMPLEMENTATION
#include <vma/vk_mem_alloc.h>

#include <slang/slang.h>
#include <slang/slang-com-ptr.h>
#include <slang/slang-com-helper.h>
#include <ktx.h>
#include <mikktspace.h>
#include <Jolt/Jolt.h>

const uint32_t WIDTH = 800;
const uint32_t HEIGHT = 600;

static std::string AppName = "01_InitInstance";
static std::string EngineName = "VECS+CPP";

class HelloTriangleApplication
{
public:
	void run()
	{
		initWindow();
		initVulkan();
		initDevice();
		swapChainCreate();
		mainLoop();
		cleanup();
	}
private:
	SDL_Window* window = nullptr;
	uint32_t queuefamilyIndex = 0;
	vk::Instance instance;
	vk::SurfaceKHR windowSurface = nullptr;
	vk::Device device;
	vk::DebugUtilsMessengerEXT debugUtilsMessenger;
	vk::CommandPool commandPool;
	vk::CommandBuffer commandBuffer;
	vk::SwapchainKHR swapChain;
	std::vector<vk::Image> swpImages;
	std::vector<vk::ImageView> imageViews;
	vk::Fence fenceWait;
	vk::Fence fenceAcquire;
	vk::Queue queue;
	VmaAllocator vmaAllocator;
	void initWindow() {
		if (!SDL_Init(SDL_INIT_EVENTS | SDL_INIT_VIDEO)) {
			SDL_Log("Couldn't initialise SDL: %s", SDL_GetError());
			return;
		}

		window = SDL_CreateWindow("VECS", WIDTH, HEIGHT, SDL_WINDOW_RESIZABLE | SDL_WINDOW_VULKAN);

		meshopt_Meshlet meshlets[2];
		meshlets->triangle_count = 9;

		tinygltf::Mesh mesh;
		mesh.name = "text";

	}
	void initVulkan() {
		if (!SDL_Vulkan_LoadLibrary(nullptr)) {
			SDL_Log("Couldn't load Vulkan: %s", SDL_GetError());
		}

		vk::ApplicationInfo applicationInfo = {
			AppName.c_str(),
			0,
			EngineName.c_str(),
			1,
			VK_API_VERSION_1_4
		};

		uint32_t sdlExtCount = 0;
		auto extChars = SDL_Vulkan_GetInstanceExtensions(&sdlExtCount);
		sdlExtCount;

		std::vector<const char *>  exts;

		for (size_t i = 0; i < sdlExtCount; i++)
		{
			exts.emplace_back(extChars[i]);
		}

		for (size_t i = 0; i < exts.size(); i++)
		{
			std::cout << extChars[i] << std::endl;
		}


		vk::InstanceCreateInfo instanceCreateInfo( vk::InstanceCreateFlags(), &applicationInfo );

		instanceCreateInfo.enabledExtensionCount = static_cast<uint32_t>(exts.size());
		instanceCreateInfo.ppEnabledExtensionNames = exts.data();

		instance = createInstance(instanceCreateInfo);
		VkSurfaceKHR surfaceTemp = nullptr;
		if (!SDL_Vulkan_CreateSurface(window, instance, nullptr, &surfaceTemp)) {
			SDL_Log("Couldn't create surface: %s", SDL_GetError());
		}
		
		windowSurface = static_cast<vk::SurfaceKHR>(surfaceTemp);

		Slang::ComPtr<slang::IGlobalSession> globalSession;
		createGlobalSession(globalSession.writeRef());
	}




	void initDevice() {
		auto physicalDevice = instance.enumeratePhysicalDevices().front();

		auto queueFamilyProperties = physicalDevice.getQueueFamilyProperties();
		auto propertyIterator = std::find_if(queueFamilyProperties.begin(), queueFamilyProperties.end(), [](vk::QueueFamilyProperties const& qfp) {return qfp.queueFlags & vk::QueueFlagBits::eGraphics; });
		size_t graphicsQueueFamilyIndex = std::distance(queueFamilyProperties.begin(), propertyIterator);
		assert(graphicsQueueFamilyIndex < queueFamilyProperties.size());
		queuefamilyIndex = static_cast<uint32_t>(graphicsQueueFamilyIndex);
		float priority = 0.0f;
		vk::DeviceQueueCreateInfo deviceQueueCreateInfo(vk::DeviceQueueCreateFlags(), queuefamilyIndex, 1, &priority);

		auto deviceCreateInfo = vk::DeviceCreateInfo(vk::DeviceCreateFlags(), deviceQueueCreateInfo);

		std::vector<const char*> ext;
		ext.emplace_back(VK_KHR_SWAPCHAIN_EXTENSION_NAME);


		deviceCreateInfo.enabledExtensionCount = ext.size();
		deviceCreateInfo.ppEnabledExtensionNames = ext.data();

		vk::PhysicalDeviceFeatures features = {};

		vk::PhysicalDeviceVulkan13Features features13 = {};
		features13.dynamicRendering = true;
		features13.synchronization2 = true;

		vk::PhysicalDeviceFeatures2 features2(features, &features13);

		deviceCreateInfo.pNext = &features2;

		device = physicalDevice.createDevice(deviceCreateInfo);
		queue = device.getQueue(queuefamilyIndex, 0);
		auto commandPoolCreateInfo = vk::CommandPoolCreateInfo(vk::CommandPoolCreateFlagBits::eResetCommandBuffer, queuefamilyIndex);

		commandPool = device.createCommandPool(commandPoolCreateInfo);

		commandBuffer = device.allocateCommandBuffers(vk::CommandBufferAllocateInfo(commandPool, vk::CommandBufferLevel::ePrimary, 1)).front();



		VmaAllocatorCreateInfo vmaCreateInfo{
		vmaCreateInfo.flags = VMA_ALLOCATOR_CREATE_KHR_DEDICATED_ALLOCATION_BIT | VMA_ALLOCATOR_CREATE_KHR_BIND_MEMORY2_BIT | VMA_ALLOCATOR_CREATE_BUFFER_DEVICE_ADDRESS_BIT,
		physicalDevice,
		device,
		0,
		nullptr,
		nullptr,
		nullptr,
		nullptr,
		instance,
		VK_API_VERSION_1_4
		};

		vmaCreateAllocator(&vmaCreateInfo, &vmaAllocator);

		glm::mat4 mat4(1);
	}

	void swapChainCreate() {
		auto physicalDevice = instance.enumeratePhysicalDevices().front();
		auto surfaceFormats = physicalDevice.getSurfaceFormatsKHR(windowSurface);

		assert(!surfaceFormats.empty());
		vk::Format format = (surfaceFormats[0].format == vk::Format::eUndefined) ? vk::Format::eB8G8R8A8Unorm : surfaceFormats[0].format;


		vk::SurfaceCapabilitiesKHR surfaceCapabilities = physicalDevice.getSurfaceCapabilitiesKHR(windowSurface);
		vk::Extent2D               swapchainExtent;
		if (surfaceCapabilities.currentExtent.width == (std::numeric_limits<uint32_t>::max)())
		{

			// If the surface size is undefined, the size is set to the size of the images requested.
			swapchainExtent.width = std::clamp(WIDTH, surfaceCapabilities.minImageExtent.width, surfaceCapabilities.maxImageExtent.width);
			swapchainExtent.height = std::clamp(HEIGHT, surfaceCapabilities.minImageExtent.height, surfaceCapabilities.maxImageExtent.height);
		}
		else
		{
			// If the surface size is defined, the swap chain size must match
			swapchainExtent = surfaceCapabilities.currentExtent;
		}
		vk::PresentModeKHR swapchainPresentMode = vk::PresentModeKHR::eFifo;
		vk::SurfaceTransformFlagBitsKHR preTransform = (surfaceCapabilities.supportedTransforms & vk::SurfaceTransformFlagBitsKHR::eIdentity)
			? vk::SurfaceTransformFlagBitsKHR::eIdentity
			: surfaceCapabilities.currentTransform;
		vk::SwapchainCreateInfoKHR swapChainCreateInfo(vk::SwapchainCreateFlagsKHR(),
			windowSurface,
			std::max(surfaceCapabilities.minImageCount, std::clamp(3u, surfaceCapabilities.minImageCount, surfaceCapabilities.maxImageCount)),
			format,
			surfaceFormats[0].colorSpace,
			swapchainExtent,
			1,
			vk::ImageUsageFlagBits::eColorAttachment,
			vk::SharingMode::eExclusive,
			queuefamilyIndex,
			preTransform,
			vk::CompositeAlphaFlagBitsKHR::eOpaque,
			swapchainPresentMode,
			true,
			nullptr);
		//swapChainCreateInfo.queueFamilyIndexCount = 1;
		//swapChainCreateInfo.pQueueFamilyIndices= &queuefamilyIndex;
		//swapChainCreateInfo.imageArrayLayers = 1;
		swapChain = device.createSwapchainKHR(swapChainCreateInfo);
		swpImages = device.getSwapchainImagesKHR(swapChain);

		imageViews.reserve(swpImages.size());
		vk::ImageViewCreateInfo imageViewCreateInfo(vk::ImageViewCreateFlags(), nullptr, vk::ImageViewType::e2D, format, {}, { vk::ImageAspectFlagBits::eColor, 0, 1, 0, 1 });
		for (auto image : swpImages) {
			imageViewCreateInfo.image = image;
			imageViews.push_back(device.createImageView(imageViewCreateInfo));
		}

		fenceWait = device.createFence(vk::FenceCreateInfo(vk::FenceCreateFlags()));
		fenceAcquire = device.createFence(vk::FenceCreateInfo(vk::FenceCreateFlags()));
	}
	bool initalTransition;
	void RandomPresent() {
		uint32_t imageIndex = 0;
		auto result = device.acquireNextImageKHR(swapChain, UINT64_MAX, nullptr, fenceAcquire, &imageIndex);

		device.waitForFences(fenceAcquire, true, UINT32_MAX);
		device.resetFences(fenceAcquire);

		commandBuffer.begin(vk::CommandBufferBeginInfo());

		auto barrier = vk::ImageMemoryBarrier2(
			vk::PipelineStageFlagBits2::eColorAttachmentOutput,
			vk::AccessFlagBits2::eNone,
			vk::PipelineStageFlagBits2::eColorAttachmentOutput,
			vk::AccessFlagBits2KHR::eColorAttachmentWrite,
			vk::ImageLayout::eUndefined,
			vk::ImageLayout::eColorAttachmentOptimal);
		barrier.setImage(swpImages[imageIndex]);
		barrier.setSubresourceRange(vk::ImageSubresourceRange(vk::ImageAspectFlagBits::eColor, 0, vk::RemainingMipLevels, 0, vk::RemainingArrayLayers));
		commandBuffer.pipelineBarrier2(vk::DependencyInfo({}, nullptr, nullptr, barrier));

		vk::RenderingAttachmentInfo attachmentInfo(imageViews[imageIndex], vk::ImageLayout::eColorAttachmentOptimal);
		attachmentInfo.clearValue = vk::ClearValue(vk::ClearColorValue((float)(rand()) / (float)(RAND_MAX), (float)(rand()) / (float)(RAND_MAX), (float)(rand()) / (float)(RAND_MAX), 1.0f));
		attachmentInfo.setLoadOp(vk::AttachmentLoadOp::eClear);
		attachmentInfo.setStoreOp(vk::AttachmentStoreOp::eStore);


		vk::RenderingInfo renderingInfo({}, vk::Rect2D(vk::Offset2D(0, 0), vk::Extent2D(WIDTH, HEIGHT)));

		renderingInfo.setLayerCount(1);
		renderingInfo.setColorAttachmentCount(1);
		renderingInfo.setColorAttachments(attachmentInfo);

		commandBuffer.beginRendering(renderingInfo);
		commandBuffer.endRendering();

		barrier = vk::ImageMemoryBarrier2(
			vk::PipelineStageFlagBits2::eColorAttachmentOutput,
			vk::AccessFlagBits2::eColorAttachmentWrite,
			vk::PipelineStageFlagBits2::eAllGraphics,
			vk::AccessFlagBits2KHR::eNone,
			vk::ImageLayout::eColorAttachmentOptimal,
			vk::ImageLayout::ePresentSrcKHR);
		barrier.setImage(swpImages[imageIndex]);
		barrier.setSubresourceRange(vk::ImageSubresourceRange(vk::ImageAspectFlagBits::eColor, 0, vk::RemainingMipLevels, 0, vk::RemainingArrayLayers));
		commandBuffer.pipelineBarrier2(vk::DependencyInfo({}, nullptr, nullptr, barrier));
		commandBuffer.end();
		vk::CommandBufferSubmitInfo cmdSubmitInfo(commandBuffer);
		vk::SubmitInfo2 submit2(vk::SubmitFlags(),nullptr,cmdSubmitInfo,nullptr);

		queue.submit2(submit2, fenceWait);


		device.waitForFences(1, &fenceWait, true, UINT64_MAX);
		device.resetFences(fenceWait);
		vk::Result result2 = vk::Result::eSuccess;
		vk::PresentInfoKHR presentInfo(0, nullptr, 1, &swapChain, &imageIndex, &result2);
		queue.presentKHR(&presentInfo);

	}

	void mainLoop() {
		bool running = true;
		SDL_Event event;
		while (running)
		{
			while (SDL_PollEvent(&event))
			{
				switch (event.type) {
				case SDL_EVENT_QUIT:
					running = false;
					break;
				case SDL_EVENT_KEY_DOWN:
					if (event.key.key == SDLK_ESCAPE) {
						running = false;
					}
					break;
				}
			}
			RandomPresent();
		}
	}
	void cleanup() {
		for (auto image : imageViews) {

			device.destroyImageView(image);
		}
		device.destroySwapchainKHR(swapChain);
		device.freeCommandBuffers(commandPool, 1, &commandBuffer);
		device.destroyCommandPool(commandPool);
		device.destroyFence(fenceWait);
		device.destroyFence(fenceAcquire);
		SDL_Vulkan_DestroySurface(instance, windowSurface, nullptr);
		windowSurface = nullptr;
		SDL_DestroyWindow(window);
		window = nullptr;
		vmaDestroyAllocator(vmaAllocator);
		device.destroy();
		instance.destroy();

		SDL_Vulkan_UnloadLibrary();
		SDL_Quit();
		auto error = SDL_GetError();
		if (error != nullptr) {
			SDL_Log("SDL Quit Error: %s", error);
		}
	}
};

int main()
{
	try {
		HelloTriangleApplication app;
		app.run();
	}
	catch (const std::exception& e) {
		std::cerr << e.what() << std::endl;
		return EXIT_FAILURE;
	}
	return EXIT_SUCCESS;
}