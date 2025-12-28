import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:animate_do/animate_do.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/services/notification_service.dart';
import '../models/medication_model.dart';

class AddMedicationScreen extends StatefulWidget {
	final String? initialMedicationName;
	final Medication? existingMedication;
	
	const AddMedicationScreen({
		super.key,
		this.initialMedicationName,
		this.existingMedication,
	});

	@override
	State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
	final _nameController = TextEditingController();
	final _dosageController = TextEditingController();
	TimeOfDay _selectedTime = TimeOfDay.now();

	@override
	void initState() {
		super.initState();
		// Pre-fill medication name if provided (from OCR scan)
		if (widget.initialMedicationName != null) {
			_nameController.text = widget.initialMedicationName!;
		}
		// Pre-fill existing medication data if editing
		if (widget.existingMedication != null) {
			_nameController.text = widget.existingMedication!.name;
			_dosageController.text = widget.existingMedication!.dosage;
			// Parse time from existing medication
			final timeParts = widget.existingMedication!.time.split(':');
			if (timeParts.length == 2) {
				final hourStr = timeParts[0];
				final minuteAndPeriod = timeParts[1].split(' ');
				if (minuteAndPeriod.length == 2) {
					int hour = int.tryParse(hourStr) ?? 0;
					int minute = int.tryParse(minuteAndPeriod[0]) ?? 0;
					final period = minuteAndPeriod[1];
					if (period == 'PM' && hour != 12) hour += 12;
					if (period == 'AM' && hour == 12) hour = 0;
					_selectedTime = TimeOfDay(hour: hour, minute: minute);
				}
			}
		}
	}

	String _formatTimeOfDay(TimeOfDay time) {
		final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
		final minute = time.minute.toString().padLeft(2, '0');
		final period = time.period == DayPeriod.am ? 'AM' : 'PM';
		return '$hour:$minute $period';
	}

	void _saveMedication() async {
		if (_nameController.text.isEmpty) {
			ScaffoldMessenger.of(context).showSnackBar(
				SnackBar(
					content: const Text("Please enter medication name"),
					backgroundColor: AppTheme.colors(context).error,
					behavior: SnackBarBehavior.floating,
					shape: RoundedRectangleBorder(
						borderRadius: BorderRadius.circular(12),
					),
				),
			);
			return;
		}

		final box = Hive.box<Medication>('medications');
		
		// Check if we're editing or adding new
		if (widget.existingMedication != null) {
			// For editing, delete the old entry and create a new one
			// (because Medication fields are final)
			final oldIndex = widget.existingMedication!.key;
			await widget.existingMedication!.delete();
			
			final updatedMedication = Medication(
				name: _nameController.text,
				dosage: _dosageController.text.isEmpty ? '1 pill' : _dosageController.text,
				time: _selectedTime.format(context),
			);
			
			// Try to add at the same index if possible, otherwise just add
			if (oldIndex is int) {
				await box.put(oldIndex, updatedMedication);
			} else {
				await box.add(updatedMedication);
			}
			
			// Schedule notification for updated medication
			try {
				await NotificationService().scheduleNotification(
					id: widget.existingMedication!.key as int? ?? 0,
					title: "Time for your meds!",
					body: "Take ${updatedMedication.name} (${updatedMedication.dosage})",
					scheduledTime: _selectedTime,
				);
			} catch (e) {
				debugPrint('⚠️ Failed to schedule notification: $e');
			}
			
			if (context.mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(
						content: const Text("✅ Medication updated!"),
						backgroundColor: AppTheme.colors(context).success,
						duration: const Duration(seconds: 2),
						behavior: SnackBarBehavior.floating,
						shape: RoundedRectangleBorder(
							borderRadius: BorderRadius.circular(12),
						),
					),
				);
				Navigator.pop(context);
			}
		} else {
			// Add new medication
			final newMed = Medication(
				name: _nameController.text,
				dosage: _dosageController.text.isEmpty ? '1 pill' : _dosageController.text,
				time: _selectedTime.format(context),
			);

			final id = await box.add(newMed);

			// Schedule Notification (with error handling)
			bool notificationScheduled = true;
			try {
				await NotificationService().scheduleNotification(
					id: id,
					title: "Time for your meds!",
					body: "Take ${newMed.name} (${newMed.dosage})",
					scheduledTime: _selectedTime,
				);
			} catch (e) {
				notificationScheduled = false;
				debugPrint('⚠️ Failed to schedule notification: $e');
			}

			if (context.mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					SnackBar(
						content: Text(
							notificationScheduled
								? "✅ Medication added & Reminder set!"
								: "✅ Medication added (Enable exact alarms in Settings for reminders)",
						),
						backgroundColor: notificationScheduled ? AppTheme.colors(context).success : AppTheme.colors(context).warning,
						duration: const Duration(seconds: 3),
						behavior: SnackBarBehavior.floating,
						action: notificationScheduled ? null : SnackBarAction(
							label: 'Settings',
							textColor: Colors.white,
							onPressed: () {
								// TODO: Open app settings
							},
						),
					),
				);
			}

			// Wait a moment for user to see the message
			await Future.delayed(const Duration(milliseconds: 500));

			// Then close screen
			if (context.mounted) {
				Navigator.pop(context);
			}
		}
	}

	Future<void> _pickTime() async {
		final palette = AppTheme.colors(context);
		final picked = await showTimePicker(
			context: context,
			initialTime: _selectedTime,
			builder: (context, child) {
				return Theme(
					data: Theme.of(context).copyWith(
						colorScheme: ColorScheme.light(
							primary: palette.primary,
							onSurface: palette.textPrimary,
						),
					),
					child: child!,
				);
			},
		);
		if (picked != null) {
			setState(() => _selectedTime = picked);
		}
	}

	@override
	Widget build(BuildContext context) {
		final palette = AppTheme.colors(context);

		return Scaffold(
			appBar: AppBar(
				title: Text(widget.existingMedication != null ? "Edit Medication" : "Add Medication"),
				backgroundColor: Colors.transparent,
				elevation: 0,
			),
			body: Container(
				decoration: BoxDecoration(

				),
				child: SingleChildScrollView(
				padding: const EdgeInsets.all(24.0),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						// Header with Icon
						FadeInDown(
							duration: const Duration(milliseconds: 400),
							child: Center(
								child: Column(
									children: [
										Container(
											padding: const EdgeInsets.all(24),
											decoration: BoxDecoration(
												color: palette.primary.withValues(alpha: 0.15),
												shape: BoxShape.circle,
											),
											child: Icon(
												Icons.medication,
												size: 64,
												color: palette.primary,
											),
										),
										const SizedBox(height: 16),
										Text(
											widget.existingMedication != null ? 'Edit Medication' : 'Add Medication',
											style: AppTheme.header().copyWith(
												fontSize: 28,
												color: palette.textPrimary,
											),
										),
										const SizedBox(height: 8),
										Text(
											widget.existingMedication != null 
												? 'Update your medication details'
												: 'Set a reminder to never miss a dose',
											style: AppTheme.body().copyWith(
												color: palette.textSecondary,
												fontSize: 14,
											),
										),
									],
								),
							),
						),

						const SizedBox(height: 32),

						// Form in GlassCard
						FadeInUp(
							duration: const Duration(milliseconds: 400),
							delay: const Duration(milliseconds: 100),
							child: GlassCard(
								child: Padding(
									padding: const EdgeInsets.all(20),
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											// Medication Name Input
											Text(
												'Medication Name',
												style: AppTheme.subHeader().copyWith(
													fontSize: 16,
													color: palette.textPrimary,
												),
											),
											const SizedBox(height: 12),
											TextField(
												controller: _nameController,
												autofocus: true,
												decoration: InputDecoration(
													hintText: 'e.g., Panadol, Aspirin',
													prefixIcon: Icon(
														Icons.medication_liquid,
														color: palette.primary,
													),
													border: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.surfaceVariant),
													),
													enabledBorder: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.surfaceVariant),
													),
													focusedBorder: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.primary, width: 2),
													),
													filled: true,
													fillColor: palette.surface,
													contentPadding: const EdgeInsets.symmetric(
														horizontal: 16,
														vertical: 16,
													),
												),
												style: AppTheme.body().copyWith(
													fontSize: 16,
													color: palette.textPrimary,
												),
											),

											const SizedBox(height: 24),

											// Dosage Input
											Text(
												'Dosage',
												style: AppTheme.subHeader().copyWith(
													fontSize: 16,
													color: palette.textPrimary,
												),
											),
											const SizedBox(height: 12),
											TextField(
												controller: _dosageController,
												decoration: InputDecoration(
													hintText: 'e.g., 500mg, 2 tablets',
													prefixIcon: Icon(
														Icons.medical_information,
														color: palette.primary,
													),
													border: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.surfaceVariant),
													),
													enabledBorder: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.surfaceVariant),
													),
													focusedBorder: OutlineInputBorder(
														borderRadius: BorderRadius.circular(12),
														borderSide: BorderSide(color: palette.primary, width: 2),
													),
													filled: true,
													fillColor: palette.surface,
													contentPadding: const EdgeInsets.symmetric(
														horizontal: 16,
														vertical: 16,
													),
												),
												style: AppTheme.body().copyWith(
													fontSize: 16,
													color: palette.textPrimary,
												),
											),

											const SizedBox(height: 24),

											// Time Picker Row
											Text(
												'Reminder Time',
												style: AppTheme.subHeader().copyWith(
													fontSize: 16,
													color: palette.textPrimary,
												),
											),
											const SizedBox(height: 12),
											InkWell(
												onTap: _pickTime,
												borderRadius: BorderRadius.circular(12),
												child: Container(
													padding: const EdgeInsets.all(16),
													decoration: BoxDecoration(
														color: palette.surface,
														borderRadius: BorderRadius.circular(12),
														border: Border.all(
															color: palette.surfaceVariant,
															width: 1,
														),
													),
													child: Row(
														children: [
															Container(
																padding: const EdgeInsets.all(10),
																decoration: BoxDecoration(
																	color: palette.primary.withValues(alpha: 0.1),
																	borderRadius: BorderRadius.circular(10),
																),
																child: Icon(
																	Icons.access_time,
																	color: palette.primary,
																	size: 24,
																),
															),
															const SizedBox(width: 16),
															Expanded(
																child: Column(
																	crossAxisAlignment: CrossAxisAlignment.start,
																	children: [
																		Text(
																			'Daily Reminder',
																			style: AppTheme.body().copyWith(
																				fontSize: 13,
																				color: palette.textSecondary,
																			),
																		),
																		const SizedBox(height: 4),
																		Text(
																			_formatTimeOfDay(_selectedTime),
																			style: AppTheme.subHeader().copyWith(
																				fontSize: 20,
																				color: palette.primary,
																			),
																		),
																	],
																),
															),
															Icon(
																Icons.chevron_right,
																color: palette.textSecondary.withValues(alpha: 0.5),
															),
														],
													),
												),
											),
										],
									),
								),
							),
						),

						const SizedBox(height: 32),

						// Save Button
						FadeInUp(
							duration: const Duration(milliseconds: 400),
							delay: const Duration(milliseconds: 200),
							child: SizedBox(
								width: double.infinity,
								height: 56,
								child: ElevatedButton(
									onPressed: _saveMedication,
									style: ElevatedButton.styleFrom(
										backgroundColor: palette.primary,
										foregroundColor: Colors.white,
										elevation: 2,
										shape: RoundedRectangleBorder(
											borderRadius: BorderRadius.circular(16),
										),
									),
									child: Row(
										mainAxisAlignment: MainAxisAlignment.center,
										children: [
											const Icon(Icons.check_circle, size: 24),
											const SizedBox(width: 8),
											Text(
												'Save Medication',
												style: const TextStyle(
													fontSize: 18,
													fontWeight: FontWeight.w600,
													letterSpacing: 0.5,
												),
											),
										],
									),
								),
							),
						),

						const SizedBox(height: 24),
					],
				),
			),
			),
		);
	}

	@override
	void dispose() {
		_nameController.dispose();
		_dosageController.dispose();
		super.dispose();
	}
}
