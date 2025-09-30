import Foundation

protocol ImagePickerDelegate: AnyObject {
    func pickedImage(imageData: Data?, id: String, imageName: String)
}

protocol ImagePickerWithCallback: ImagePickerDelegate {
    func pickedImage(imageData: Data?, id: String, imageName: String, completion: @escaping (String) -> Void)
}
