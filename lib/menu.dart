import 'package:flutter/material.dart';
import 'constantes.dart';
import 'memorama.dart';

class MenuScreen extends StatelessWidget {
	const MenuScreen({super.key});

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: Colors.grey[100],
			body: SafeArea(
				child: Center(
					child: Column(
						mainAxisSize: MainAxisSize.min,
						children: [
							const Text(
								'Memorama',
								style: TextStyle(
									fontSize: 36,
									fontWeight: FontWeight.w700,
								),
							),
							const SizedBox(height: 16),
							SizedBox(
								width: 220,
								height: 56,
								child: ElevatedButton(
									style: ElevatedButton.styleFrom(
										backgroundColor: amarillo,
										foregroundColor: Colors.black,
									),
									onPressed: () {
										Navigator.of(context).push(
											MaterialPageRoute(
												builder: (_) => const MemoryGameScreen(),
											),
										);
									},
									child: const Text(
										'Iniciar',
										style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
									),
								),
							),
						],
					),
				),
			),
		);
	}
}
