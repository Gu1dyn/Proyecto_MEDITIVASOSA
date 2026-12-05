import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../services/auth_service.dart';
import '../home/main_shell.dart';

/// Pantalla 00 · Inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usuario = TextEditingController();
  final _clave = TextEditingController();
  bool _ocultar = true;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _usuario.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_usuario.text.trim().isEmpty || _clave.text.isEmpty) {
      setState(() => _error = 'Escribe tu usuario y tu contraseña.');
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    final ok = await AuthService.instance.iniciarSesion(_usuario.text, _clave.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainShell()));
    } else {
      setState(() {
        _cargando = false;
        _error = 'Usuario o contraseña incorrectos.';
      });
    }
  }

  void _ayuda() => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Necesitas ayuda?'),
          content: const Text(
              'Pide a tu cuidador o al personal de salud que te acompaña que te ayude a recordar tu usuario y contraseña.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Entendido'))
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 12),
            Center(
              child: Image.asset(
                'assets/images/logo.png',
                height: 150,
                errorBuilder: (_, __, ___) => Container(
                  height: 120,
                  width: 120,
                  decoration: const BoxDecoration(
                      color: AppColors.greenLight, shape: BoxShape.circle),
                  child: const Icon(Icons.medication_rounded,
                      size: 64, color: AppColors.green),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Te damos la bienvenida',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text('Inicia sesión para ver tus medicamentos y horarios.',
                style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 24),
            const Text('Usuario', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _usuario,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(hintText: 'Escribe tu usuario'),
            ),
            const SizedBox(height: 16),
            const Text('Contraseña', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _clave,
              obscureText: _ocultar,
              onSubmitted: (_) => _entrar(),
              decoration: InputDecoration(
                hintText: 'Tu contraseña',
                suffixIcon: TextButton.icon(
                  onPressed: () => setState(() => _ocultar = !_ocultar),
                  icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off, size: 18),
                  label: Text(_ocultar ? 'Mostrar' : 'Ocultar'),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _cargando ? null : _entrar,
              child: _cargando
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Iniciar sesión', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.tarjeta(color: AppColors.greenLight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.help_outline, color: AppColors.green),
                    SizedBox(width: 8),
                    Text('¿Necesitas ayuda?',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  const Text('Si tienes dificultades para entrar, puedes solicitar ayuda.'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: Colors.white),
                    onPressed: _ayuda,
                    child: const Text('Solicitar ayuda'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
