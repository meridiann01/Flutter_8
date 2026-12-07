import 'package:flutter/material.dart';

// цвета приложения (тёмная неоновая тема, как в прошлой работе)
const Color colorCard = Color(0xFF111827); // фон полей и карточек
const Color colorRed = Color(0xFFFF1744); // акцентный красный
const Color colorBlue = Color(0xFF00B0FF); // акцентный синий

// тип поля — определяет, какая валидация будет применяться
enum InputFieldType { name, email, password }

// кастомное текстовое поле: подходит для имени, email, пароля
// и подтверждения пароля — валидация, иконка слева, у паролей
// кнопка показа/скрытия текста, переход фокуса к следующему полю
class CustomTextFormField extends StatefulWidget {
  final InputFieldType inputType; // тип поля (вид валидации)
  final String labelText; // метка поля
  final String hintText; // подсказка
  final Widget prefixIcon; // иконка слева
  final TextEditingController controller; // контроллер поля

  // контроллер поля «Пароль» — нужен только для подтверждения пароля
  final TextEditingController? compareWith;

  const CustomTextFormField({
    super.key,
    required this.inputType,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    required this.controller,
    this.compareWith,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _hidePassword = true; // скрыт ли пароль

  // валидация: возвращает текст ошибки или null, если всё корректно
  String? _validator(String? value) {
    // поле не может быть пустым и неопределённым
    if (value == null || value.trim().isEmpty) {
      return "Поле не может быть пустым";
    }

    switch (widget.inputType) {
      // полное имя — только буквы и пробелы
      case InputFieldType.name:
        final reg = RegExp(r'^[A-Za-zА-Яа-яЁё\s]+$');
        if (!reg.hasMatch(value)) {
          return "Полное имя может содержать только буквы и пробелы";
        }

      // email — текст до @, домен после @, точка в домене
      case InputFieldType.email:
        final reg = RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z]{2,}$');
        if (!reg.hasMatch(value)) {
          return "Некорректный email";
        }

      // пароль — не менее 6 символов, буквы, цифры и символы (+, _, -)
      case InputFieldType.password:
        final reg = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[+\-_]).{6,}$');
        if (!reg.hasMatch(value)) {
          return "Не менее 6 символов: буквы, цифры и символы (+, _, -)";
        }
        // для подтверждения пароля — проверка совпадения
        if (widget.compareWith != null && value != widget.compareWith!.text) {
          return "Пароли не совпадают";
        }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isPassword = widget.inputType == InputFieldType.password;

    return TextFormField(
      controller: widget.controller,
      validator: _validator,
      // маскируем символы у паролей
      obscureText: isPassword && _hidePassword,
      // у email — клавиатура с @ и точкой
      keyboardType: widget.inputType == InputFieldType.email
          ? TextInputType.emailAddress
          : TextInputType.text,
      // переход фокуса к следующему полю (2 способ из методички)
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: widget.labelText,
        labelStyle: const TextStyle(color: Colors.white70),
        hintText: widget.hintText,
        hintStyle: const TextStyle(color: Colors.grey),
        prefixIcon: widget.prefixIcon,
        // кнопка показа/скрытия пароля справа
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _hidePassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
                onPressed: () =>
                    setState(() => _hidePassword = !_hidePassword),
              )
            : null,
        filled: true,
        fillColor: colorCard,
        // границы поля в разных состояниях
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: colorBlue, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: colorRed, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: colorRed, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
