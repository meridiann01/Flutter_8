import 'package:flutter/material.dart';

import '../widgets/text_field.dart';

// экран регистрации;
// открывается с экрана авторизации через pushNamed, поэтому в AppBar
// сама появляется стрелка «назад» (возврат по схеме);
// после успешной регистрации — возврат на авторизацию (pop) с передачей
// имени и email через результат: они подставятся в форму входа и
// попадут в профиль после авторизации
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ключ формы — через него вызывается валидация всех полей
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // отправка формы: валидация и возврат на авторизацию
  void _submit() {
    FocusScope.of(context).unfocus(); // прячем клавиатуру

    if (_formKey.currentState!.validate()) {
      // уведомление общее (ScaffoldMessenger) — видно и после возврата
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Регистрация прошла успешно!")),
      );

      // «возврат» на предыдущий экран (авторизацию) с передачей данных
      Navigator.pop(context, {
        'fullName': _nameController.text.trim(),
        'email': _emailController.text.trim(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: colorCard,
        centerTitle: true,
        title: const Text(
          "РЕГИСТРАЦИЯ",
          style: TextStyle(color: colorRed, fontWeight: FontWeight.bold),
        ),
      ),
      // обёртка SingleChildScrollView — чтобы форма не вылезала за экран при клавиатуре
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // аватар
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorCard,
                  border: Border.all(color: colorRed, width: 2),
                ),
                child: const Icon(Icons.person_add, size: 56, color: colorRed),
              ),

              // полное имя
              CustomTextFormField(
                inputType: InputFieldType.name,
                labelText: "Полное имя:",
                hintText: "Иванов Иван Иванович",
                prefixIcon: const Icon(Icons.person, color: colorBlue),
                controller: _nameController,
              ),
              const SizedBox(height: 12),

              // email
              CustomTextFormField(
                inputType: InputFieldType.email,
                labelText: "Email:",
                hintText: "example@mail.com",
                prefixIcon: const Icon(Icons.email, color: colorBlue),
                controller: _emailController,
              ),
              const SizedBox(height: 12),

              // пароль
              CustomTextFormField(
                inputType: InputFieldType.password,
                labelText: "Пароль:",
                hintText: "Не менее 6 символов",
                prefixIcon: const Icon(Icons.lock, color: colorBlue),
                controller: _passwordController,
              ),
              const SizedBox(height: 12),

              // подтверждение пароля: compareWith — контроллер поля «Пароль»
              CustomTextFormField(
                inputType: InputFieldType.password,
                labelText: "Подтвердите пароль:",
                hintText: "Повторите пароль",
                prefixIcon: const Icon(Icons.lock_outline, color: colorBlue),
                controller: _confirmController,
                compareWith: _passwordController,
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorRed,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text("Зарегистрироваться"),
              ),

              // возврат на авторизацию (стрелка «назад» делает то же самое)
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Уже есть аккаунт? Войти",
                  style: TextStyle(color: colorBlue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
