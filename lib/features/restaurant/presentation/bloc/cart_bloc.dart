import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/menu_item.dart';

/// Pure cart math. No HTTP, no auth — pricing comes from the server only at
/// checkout time (spec non-negotiables: "All money values come from the
/// server").
///
/// Each cart line is keyed by `(menuItemId, sizeId, sortedExtraIds)` so two
/// identical configurations stack rather than duplicating.
class CartLine extends Equatable {
  const CartLine({
    required this.menuItemId,
    required this.restaurantId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    this.imageUrl = '',
    this.sizeId,
    this.sizeName,
    this.extraIds = const [],
    this.extraNames = const [],
    this.specialInstructions = '',
  });

  final String menuItemId;
  final String restaurantId;
  final String name;
  final double unitPrice;
  final int quantity;
  final String imageUrl;
  final String? sizeId;
  final String? sizeName;
  final List<String> extraIds;
  final List<String> extraNames;
  final String specialInstructions;

  String get key {
    final extras = [...extraIds]..sort();
    return '$menuItemId|${sizeId ?? ''}|${extras.join(',')}|$specialInstructions';
  }

  double get lineTotal => unitPrice * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
        menuItemId: menuItemId,
        restaurantId: restaurantId,
        name: name,
        unitPrice: unitPrice,
        quantity: quantity ?? this.quantity,
        imageUrl: imageUrl,
        sizeId: sizeId,
        sizeName: sizeName,
        extraIds: extraIds,
        extraNames: extraNames,
        specialInstructions: specialInstructions,
      );

  @override
  List<Object?> get props => [
        menuItemId,
        restaurantId,
        unitPrice,
        quantity,
        sizeId,
        extraIds,
        specialInstructions,
      ];
}

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => const [];
}

class CartItemAdded extends CartEvent {
  const CartItemAdded({
    required this.item,
    required this.restaurantId,
    this.size,
    this.extras = const [],
    this.specialInstructions = '',
    this.quantity = 1,
  });
  final MenuItem item;
  final String restaurantId;
  final ItemSize? size;
  final List<ItemExtra> extras;
  final String specialInstructions;
  final int quantity;

  @override
  List<Object?> get props =>
      [item.id, restaurantId, size?.id, extras.map((e) => e.id).toList(),
        specialInstructions, quantity];
}

class CartLineIncremented extends CartEvent {
  const CartLineIncremented(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
}

class CartLineDecremented extends CartEvent {
  const CartLineDecremented(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
}

class CartLineRemoved extends CartEvent {
  const CartLineRemoved(this.key);
  final String key;
  @override
  List<Object?> get props => [key];
}

class CartCleared extends CartEvent {
  const CartCleared();
}

class CartGroupCleared extends CartEvent {
  const CartGroupCleared(this.restaurantId);
  final String restaurantId;
  @override
  List<Object?> get props => [restaurantId];
}

class CartGroupNoteChanged extends CartEvent {
  const CartGroupNoteChanged({
    required this.restaurantId,
    required this.note,
  });
  final String restaurantId;
  final String note;
  @override
  List<Object?> get props => [restaurantId, note];
}

class CartGroup {
  const CartGroup({
    required this.restaurantId,
    required this.lines,
    this.note = '',
  });
  final String restaurantId;
  final List<CartLine> lines;
  final String note;

  double get subtotal =>
      lines.fold<double>(0, (sum, l) => sum + l.lineTotal);
  int get itemCount => lines.fold<int>(0, (sum, l) => sum + l.quantity);

  CartGroup copyWith({List<CartLine>? lines, String? note}) => CartGroup(
        restaurantId: restaurantId,
        lines: lines ?? this.lines,
        note: note ?? this.note,
      );
}

class CartState extends Equatable {
  const CartState({
    this.lines = const [],
    this.groupNotes = const {},
  });

  /// Flat list of cart lines across every restaurant.
  final List<CartLine> lines;

  /// Per-restaurant note left for the kitchen, keyed by restaurantId.
  final Map<String, String> groupNotes;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);
  double get subtotal => lines.fold<double>(0, (sum, l) => sum + l.lineTotal);

  /// Convenience for callers that still expect the legacy single-cart
  /// shape — returns the first restaurant id present, or null when
  /// empty. New code should use [groupsByRestaurant] instead.
  String? get restaurantId => lines.isEmpty ? null : lines.first.restaurantId;

  /// Lines grouped by restaurant, preserving insertion order.
  Map<String, CartGroup> get groupsByRestaurant {
    final map = <String, List<CartLine>>{};
    for (final l in lines) {
      map.putIfAbsent(l.restaurantId, () => []).add(l);
    }
    return {
      for (final entry in map.entries)
        entry.key: CartGroup(
          restaurantId: entry.key,
          lines: entry.value,
          note: groupNotes[entry.key] ?? '',
        ),
    };
  }

  CartGroup? groupFor(String restaurantId) {
    final groupLines =
        lines.where((l) => l.restaurantId == restaurantId).toList();
    if (groupLines.isEmpty) return null;
    return CartGroup(
      restaurantId: restaurantId,
      lines: groupLines,
      note: groupNotes[restaurantId] ?? '',
    );
  }

  CartState copyWith({
    List<CartLine>? lines,
    Map<String, String>? groupNotes,
  }) =>
      CartState(
        lines: lines ?? this.lines,
        groupNotes: groupNotes ?? this.groupNotes,
      );

  @override
  List<Object?> get props => [lines, groupNotes];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<CartItemAdded>(_onAdd);
    on<CartLineIncremented>(_onIncrement);
    on<CartLineDecremented>(_onDecrement);
    on<CartLineRemoved>(_onRemove);
    on<CartCleared>((_, emit) => emit(const CartState()));
    on<CartGroupCleared>(_onGroupCleared);
    on<CartGroupNoteChanged>(_onGroupNoteChanged);
  }

  void _onAdd(CartItemAdded event, Emitter<CartState> emit) {
    // Multi-restaurant cart: items from different restaurants coexist
    // in the same cart and are surfaced as separate groups in the UI.
    final unit = event.item.basePrice +
        (event.size?.priceModifier ?? 0) +
        event.extras.fold<double>(0, (sum, e) => sum + e.price);

    final newLine = CartLine(
      menuItemId: event.item.id,
      restaurantId: event.restaurantId,
      name: event.item.name,
      unitPrice: unit,
      quantity: event.quantity,
      imageUrl: event.item.imageUrl,
      sizeId: event.size?.id,
      sizeName: event.size?.name,
      extraIds: event.extras.map((e) => e.id).toList(growable: false),
      extraNames: event.extras.map((e) => e.name).toList(growable: false),
      specialInstructions: event.specialInstructions,
    );

    final lines = List<CartLine>.from(state.lines);
    final idx = lines.indexWhere((l) => l.key == newLine.key);
    if (idx >= 0) {
      lines[idx] =
          lines[idx].copyWith(quantity: lines[idx].quantity + event.quantity);
    } else {
      lines.add(newLine);
    }
    emit(state.copyWith(lines: lines));
  }

  void _onIncrement(CartLineIncremented event, Emitter<CartState> emit) {
    emit(_mapLines((line) =>
        line.key == event.key ? line.copyWith(quantity: line.quantity + 1) : line));
  }

  void _onDecrement(CartLineDecremented event, Emitter<CartState> emit) {
    final lines = state.lines.map((line) {
      if (line.key != event.key) return line;
      return line.copyWith(quantity: line.quantity - 1);
    }).where((l) => l.quantity > 0).toList(growable: false);
    emit(_pruneNotes(state.copyWith(lines: lines)));
  }

  void _onRemove(CartLineRemoved event, Emitter<CartState> emit) {
    final lines =
        state.lines.where((l) => l.key != event.key).toList(growable: false);
    emit(_pruneNotes(state.copyWith(lines: lines)));
  }

  void _onGroupCleared(CartGroupCleared event, Emitter<CartState> emit) {
    final lines = state.lines
        .where((l) => l.restaurantId != event.restaurantId)
        .toList(growable: false);
    final notes = Map<String, String>.from(state.groupNotes)
      ..remove(event.restaurantId);
    emit(state.copyWith(lines: lines, groupNotes: notes));
  }

  void _onGroupNoteChanged(
      CartGroupNoteChanged event, Emitter<CartState> emit) {
    final notes = Map<String, String>.from(state.groupNotes);
    if (event.note.trim().isEmpty) {
      notes.remove(event.restaurantId);
    } else {
      notes[event.restaurantId] = event.note;
    }
    emit(state.copyWith(groupNotes: notes));
  }

  CartState _mapLines(CartLine Function(CartLine) f) {
    return state.copyWith(
      lines: state.lines.map(f).toList(growable: false),
    );
  }

  /// Drop note entries for restaurants that no longer have any lines
  /// (so cleared groups don't leave orphan notes lingering).
  CartState _pruneNotes(CartState s) {
    if (s.groupNotes.isEmpty) return s;
    final activeIds = s.lines.map((l) => l.restaurantId).toSet();
    final pruned = {
      for (final entry in s.groupNotes.entries)
        if (activeIds.contains(entry.key)) entry.key: entry.value,
    };
    if (pruned.length == s.groupNotes.length) return s;
    return s.copyWith(groupNotes: pruned);
  }
}
