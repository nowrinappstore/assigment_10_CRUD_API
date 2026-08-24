class Urls {
  static String baseURL = 'https://crud-api-ostad-live.onrender.com/api/v1';
  static String readProductURL = '$baseURL/ReadProduct';
  static String createProductURL = '$baseURL/CreateProduct';

  static String deleteProduct(String productId)=> '$baseURL/DeleteProduct/$productId';

  static String updateProduct(String productID) =>'$baseURL/UpdateProduct/$productID';
  
}





