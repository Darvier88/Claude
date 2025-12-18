import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:token_app/constants/api_constant.dart';
import 'register_event.dart';
import 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc() : super(RegisterInitial()) {
    on<RegisterUser>(_onRegisterUser);
  }

  Future<void> _onRegisterUser(RegisterUser event, Emitter<RegisterState> emit) async {
    emit(RegisterLoading());

    final bodyData = {
      "full_name": event.fullName.trim(),
      "email": event.email.trim(),
      "password": event.password.trim(),
    };

    if (event.phone != null && event.phone!.trim().isNotEmpty) {
      bodyData["phone"] = event.phone!.trim();
    }

    final body = jsonEncode(bodyData);

    try {
      final response = await http.post(
        Uri.https(ApiUrl.baseUrl, ApiUrl.registerAttenderEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData.containsKey("_id")) {
          emit(RegisterSuccess());
        } else {
          emit(RegisterFailure(message: "Error en el registro"));
        }
      } else {
        emit(
          RegisterFailure(
            message:
                response.body.contains("message")
                    ? jsonDecode(response.body)["message"]
                    : "Error en el registro",
          ),
        );
      }
    } catch (e) {
      emit(RegisterFailure(message: "Error de conexión"));
    }
  }
}
