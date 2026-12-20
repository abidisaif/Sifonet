import 'package:drop_down_list/drop_down_list.dart';
import 'package:drop_down_list/model/selected_list_item.dart';
import 'package:flutter/material.dart';

class CustomDropdownSearch extends StatefulWidget {
  final String? title;
  final List<SelectedListItem> listdata;
  final TextEditingController dropdownSelectedName;
  final TextEditingController dropdownSelectedId;

  const CustomDropdownSearch({
    super.key,
    this.title,
    required this.listdata,
    required this.dropdownSelectedName,
    required this.dropdownSelectedId,
  });
  @override
  State<CustomDropdownSearch> createState() => _CustomDropdownSearchState();
}

class _CustomDropdownSearchState extends State<CustomDropdownSearch> {
  void showDropdownSearch() {
    DropDownState(
      dropDown: DropDown(
        isDismissible: true,
        bottomSheetTitle: Text(
          widget.title!,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
        ),
        submitButtonText: 'Save',
        clearButtonText: 'Clear',
        data: widget.listdata,
        onSelected: (List<dynamic> selectedItems) {
          SelectedListItem selectedListItem = selectedItems[0];
          widget.dropdownSelectedName.text = selectedListItem.data;
          widget.dropdownSelectedId.text = selectedListItem.data;
        },
      ),
    ).showModal(context);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.dropdownSelectedName,
      cursorColor: Colors.black,

      onTap: () {
        FocusScope.of(context).unfocus();
        showDropdownSearch();
      },

      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.black12,
        contentPadding: const EdgeInsets.only(
          left: 8,
          bottom: 0,
          top: 0,
          right: 15,
        ),

        hintText: widget.dropdownSelectedName.text == ""
            ? widget.title
            : widget.dropdownSelectedName.text,

        border: const OutlineInputBorder(
          borderSide: BorderSide(width: 0, style: BorderStyle.none),
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
        ),
      ),
    );
  }
}
