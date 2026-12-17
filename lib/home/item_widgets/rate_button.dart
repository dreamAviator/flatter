import 'package:flatter/Services/subsonic_service.dart';
import 'package:flatter/main.dart';
import 'package:flatter/useful_scripts.dart';
import 'package:material_ui/material_ui.dart';

class RateButton extends StatefulWidget {
  const RateButton({super.key,required this.id,required this.initialRating,required this.name,this.updateNotifier,this.subsonicService,this.isCurrentSong});
  final String? id;
  final int initialRating;
  final String name;
  final UpdateNotifier? updateNotifier;
  final SubsonicService? subsonicService;
  final bool? isCurrentSong;

  @override
  State<RateButton> createState() => _RateButtonState();
}

class _RateButtonState extends State<RateButton> {
  late int rating;

  @override
  void initState() {
    super.initState();
    rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    print("hi building");
    print(rating);

    void showRatePopup(BuildContext context, String id,int initialRating, String name,[UpdateNotifier? updateNotifier,SubsonicService? subsonicService,bool? isCurrentSong]) {
      subsonicService ??= SubsonicService();
      showDialog(
          context: context,
          barrierDismissible: true,
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder: (BuildContext context,setState) {
                void setRating(int newRating) {
                  subsonicService!.rate(id, newRating);
                  if (isCurrentSong == true) {
                    playerControl.mediaItem.add(playerControl.mediaItem.value?.copyWith(extras: {
                      ...?playerControl.mediaItem.value?.extras,
                      'userRating':newRating,
                    }));
                  }
                  setState(() {
                    print("hmm");
                    print(newRating);
                    rating = newRating;
                  });
                  updateNotifier?.notify();
                  Navigator.of(context).pop();
                }

                return AlertDialog(
                  constraints: BoxConstraints(maxWidth: 560),
                  title: Center(child: Text("Rate $name")),
                  content: Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      primary: true,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [//i know there is a lot of duplicate not necessary stuff here, but idrc rn
                          if (initialRating >= 1) IconButton(
                            icon: Icon(Icons.star),
                            onPressed: () {
                              if (initialRating == 1) {
                                setRating(0);
                              } else {
                                setRating(1);
                              }
                            },
                          ) else IconButton(
                            icon: Icon(Icons.star_border),
                            onPressed: () {
                              if (initialRating == 1) {
                                setRating(0);
                              } else {
                                setRating(1);
                              }
                            },
                          ),
                          if (initialRating >= 2) IconButton(
                            icon: Icon(Icons.star),
                            onPressed: () {
                              if (initialRating == 2) {
                                setRating(0);
                              } else {
                                setRating(2);
                              }
                            },
                          ) else IconButton(
                            icon: Icon(Icons.star_border),
                            onPressed: () {
                              if (initialRating == 2) {
                                setRating(0);
                              } else {
                                setRating(2);
                              }
                            },
                          ),
                          if (initialRating >= 3) IconButton(
                            icon: Icon(Icons.star),
                            onPressed: () {
                              if (initialRating == 3) {
                                setRating(0);
                              } else {
                                setRating(3);
                              }
                            },
                          ) else IconButton(
                            icon: Icon(Icons.star_border),
                            onPressed: () {
                              if (initialRating == 3) {
                                setRating(0);
                              } else {
                                setRating(3);
                              }
                            },
                          ),
                          if (initialRating >= 4) IconButton(
                            icon: Icon(Icons.star),
                            onPressed: () {
                              if (initialRating == 4) {
                                setRating(0);
                              } else {
                                setRating(4);
                              }
                            },
                          ) else IconButton(
                            icon: Icon(Icons.star_border),
                            onPressed: () {
                              if (initialRating == 4) {
                                setRating(0);
                              } else {
                                setRating(4);
                              }
                            },
                          ),
                          if (initialRating >= 5) IconButton(
                            icon: Icon(Icons.star),
                            onPressed: () {
                              if (initialRating == 5) {
                                setRating(0);
                              } else {
                                setRating(5);
                              }
                            },
                          ) else IconButton(
                            icon: Icon(Icons.star_border),
                            onPressed: () {
                              if (initialRating == 5) {
                                setRating(0);
                              } else {
                                setRating(5);
                              }
                            },
                          ),

                        ],

                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text("Close"),
                    )
                  ],
                  actionsAlignment: MainAxisAlignment.center,
                );
              },
            );
          }
      );
    }

    if (rating == 0 || widget.id == null) {
      return IconButton(
        icon: Icon(Icons.thumbs_up_down_outlined),
        onPressed: () {
          if (widget.id != null) {
            showRatePopup(context, widget.id!, rating, widget.name,widget.updateNotifier,widget.subsonicService,widget.isCurrentSong);
          }
        },
      );
    } else {
      return IconButton(
        icon: Icon(Icons.thumbs_up_down),
        onPressed: () {
          showRatePopup(context, widget.id!, rating, widget.name,widget.updateNotifier,widget.subsonicService,widget.isCurrentSong);
        },
      );
    }
  }
}