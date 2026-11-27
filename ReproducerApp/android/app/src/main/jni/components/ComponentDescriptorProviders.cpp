#include <react/renderer/componentregistry/ComponentDescriptorProvider.h>
#include <react/renderer/components/view/ViewComponentDescriptor.h>
#include <react/renderer/components/androidswitch/AndroidSwitchComponentDescriptor.h>
#include <react/renderer/components/progressbar/AndroidProgressBarComponentDescriptor.h>
#include <react/renderer/components/safeareaview/SafeAreaViewComponentDescriptor.h>
#include <react/renderer/components/modal/ModalHostViewComponentDescriptor.h>
#include <react/renderer/components/virtualview/VirtualViewComponentDescriptor.h>

namespace facebook::react {

ComponentDescriptorProvider androidSwitchComponentDescriptorProvider() {
  return concreteComponentDescriptorProvider<AndroidSwitchComponentDescriptor>();
}

ComponentDescriptorProvider androidProgressBarComponentDescriptorProvider() {
  return concreteComponentDescriptorProvider<AndroidProgressBarComponentDescriptor>();
}

ComponentDescriptorProvider safeAreaViewComponentDescriptorProvider() {
  return concreteComponentDescriptorProvider<SafeAreaViewComponentDescriptor>();
}

ComponentDescriptorProvider modalHostViewComponentDescriptorProvider() {
  return concreteComponentDescriptorProvider<ModalHostViewComponentDescriptor>();
}

ComponentDescriptorProvider virtualViewComponentDescriptorProvider() {
  return concreteComponentDescriptorProvider<VirtualViewComponentDescriptor>();
}

} // namespace facebook::react
