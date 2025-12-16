class StateModel {
  final String state;
  final List<String> districts;

  StateModel({
    required this.state,
    required this.districts,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      state: json['state'],
      districts: List<String>.from(json['districts']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'state': state,
      'districts': districts,
    };
  }
}

class StatesResponse {
  final List<StateModel> states;

  StatesResponse({required this.states});

  factory StatesResponse.fromJson(Map<String, dynamic> json) {
    return StatesResponse(
      states: List<StateModel>.from(
        json['states'].map((x) => StateModel.fromJson(x)),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'states': states.map((x) => x.toJson()).toList(),
    };
  }
}
