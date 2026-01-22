class User{
  final int age;
  final String firstname;

  User({
    required this.age, 
    required this.firstname}
    );
    factory User.fromJson(Map<String,dynamic>json)=>User(
  age:json['age'],
  firstname: json['firstName'], 
);
}