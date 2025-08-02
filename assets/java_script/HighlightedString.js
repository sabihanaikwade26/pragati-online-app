/*!
 ------------------------------------------------------------------------
 // Search Highlighted String
 ------------------------------------------------------------------------
 */
var selectedText;
var result1;
var selecttextrange;
var start = 0, end = 0;
var curElement;

function getSelectionCharOffsetsWithin(element) {

	var sel, range, priorRange;

	if (typeof window.getSelection != "undefined") {
		range = window.getSelection().getRangeAt(0);
		priorRange = range.cloneRange();
		priorRange.selectNodeContents(element);
		priorRange.setEnd(range.startContainer, range.startOffset);
		start = priorRange.toString().length;
		end = start + range.toString().length;
	} else if (typeof document.selection != "undefined"
			&& (sel = document.selection).type != "Control") {
		range = sel.createRange();
		priorRange = document.body.createTextRange();
		priorRange.moveToElementText(element);
		priorRange.setEndPoint("StartToEnd", range);
		start = priorRange.text.length;
		end = start + range.text.length;
	}
	selecttextrange = range.toString();
	//alert(range.toString());
	return {
		start : start,
		end : end
	};
}

function alertSelection() {
	var mainDiv = document.body;
	var sel = getSelectionCharOffsetsWithin(mainDiv);
	getHighlightedString();
	result1 = sel.start + "," + sel.end;
	return result1;

}

function getHighlightedString() {
	var text = document.getSelection();
	startIndex = text.anchorOffset;
	endIndex = text.focusOffset;
	selectedText = text.anchorNode.textContent.substr(startIndex, endIndex
			- text.anchorOffset);
	return selecttextrange;
}



function getTextNodesIn(node) {
	var textNodes = [];
	if (node.nodeType == 3) {
		textNodes.push(node);
	} else {
		var children = node.childNodes;
		for ( var i = 0, len = children.length; i < len; ++i) {
			textNodes.push.apply(textNodes, getTextNodesIn(children[i]));
		}
	}
	return textNodes;
}

function setselectionrange(el, start, end, flag, type) {
//		alert("F =" + flag+" T = "+type);
	if (document.createRange && window.getSelection) {

		var range = document.createRange();
		range.selectNodeContents(el);
		var textNodes = getTextNodesIn(el);
		var foundStart = false;
		var charCount = 0, endCharCount;

		for ( var i = 0, textNode; textNode = textNodes[i++];) {
			endCharCount = charCount + textNode.length;
			if (!foundStart
					&& start >= charCount
					&& (start < endCharCount || (start == endCharCount && i < textNodes.length))) {
				range.setStart(textNode, start - charCount);
				foundStart = true;

			}
			if (foundStart && end <= endCharCount) {
				range.setEnd(textNode, end - charCount);
				break;
			}
			charCount = endCharCount;
		}

		var sel = window.getSelection();
		sel.removeAllRanges();
		sel.addRange(range);
	} else if (document.selection && document.body.createTextRange) {
		var textRange = document.body.createTextRange();
		textRange.moveToElementText(el);
		textRange.collapse(true);
		textRange.moveEnd("character", end);
		textRange.moveStart("character", start);
		textRange.select();
	}
	
	if (flag === 'highlight') {
		if (type == 'audio') {

			highlight("yellow");

		} else if (type == 'video') {

			highlight("orange");

		} else if(type === undefined) {
			
			highlight("pink");

		}else{
			
			highlight(type);
		
		}
		console.log("HighlightedString ::: setselectionrange() :: STEP 1");
		highlightid("h" + start, start, type);
	} else if (flag === 'highlightnight') {
		highlight("yellow");
		makeEditableAndChangeTextColor('000000');
		highlightid("n" + start, start, type);
	} else if (flag === 'note'|| flag === 'note_tm')  {
			highlight("Aquamarine");
			highlightid("n" + start, start, flag);

	} else if (flag === 'notenight') {
		highlight("Aquamarine");
		makeEditableAndChangeTextColor('000000');
		highlightid("n" + start, start, type);

	} else if (flag === 'remove') {
		removeId("h" + start);
		removehighlight("transparent");
	
	}
	else if (flag === 'removenote') {
		removeId("n" + start);
		removehighlight("transparent");
	
	}else if (flag === 'removenight') {
		removeId("h" + start);
		removehighlight("transparent");
		makeEditableAndChangeTextColor('white');
	}
	else if (flag === 'removenightnote') {
		removeId("n" + start);
		removehighlight("transparent");
		makeEditableAndChangeTextColor('white');
	}
	else if (flag === 'audio') {
				highlight("yellow");
			highlightid("h" + start, start, flag);
		}
	else if (flag === 'video') {
		highlight("orange");
	highlightid("h" + start, start, flag);
}
} 

function getchangedtext(el, start, end) {
	if (document.createRange && window.getSelection) {

		var range = document.createRange();
		range.selectNodeContents(el);
		var textNodes = getTextNodesIn(el);
		var foundStart = false;
		var charCount = 0, endCharCount;

		for ( var i = 0, textNode; textNode = textNodes[i++];) {
			endCharCount = charCount + textNode.length;
			if (!foundStart
					&& start >= charCount
					&& (start < endCharCount || (start == endCharCount && i < textNodes.length))) {
				range.setStart(textNode, start - charCount);
				foundStart = true;

			}
			if (foundStart && end <= endCharCount) {
				range.setEnd(textNode, end - charCount);
				break;
			}
			charCount = endCharCount;
		}

		var sel = window.getSelection();
		sel.removeAllRanges();
		sel.addRange(range);
	} else if (document.selection && document.body.createTextRange) {
		var textRange = document.body.createTextRange();
		textRange.moveToElementText(el);
		textRange.collapse(true);
		textRange.moveEnd("character", end);
		textRange.moveStart("character", start);
		textRange.select();
	}
	window.TextSelection.setChangedText(window.getSelection().toString());
}
function removeId(ele) {
	var elem = document.getElementById(ele);
	elem.parentNode.removeChild(elem);
	return false;
}
function makeEditableAndHighlight(colour, textcolor) {
	var range, sel = window.getSelection();
	if (sel.rangeCount && sel.getRangeAt) {
		range = sel.getRangeAt(0);

	}
	document.designMode = "on";
	if (range) {
		// sel.removeAllRanges();
		sel.addRange(range);
		//        alert(sel.addRange(range));

	}
	// Use HiliteColor since some browsers apply BackColor to the whole block
	if (!document.execCommand("HiliteColor", true, colour)) {
		document.execCommand("BackColor", true, colour);
	}

	document.designMode = "off";
}
function makeEditableAndChangeTextColor(textcolor) {
	var range, sel = window.getSelection();
	if (sel.rangeCount && sel.getRangeAt) {
		range = sel.getRangeAt(0);

	}
	document.designMode = "on";
	if (range) {
		// sel.removeAllRanges();
		sel.addRange(range);
		//        alert(sel.addRange(range));

	}

	document.execCommand('ForeColor', false, textcolor);

	document.designMode = "off";
}

function highlight(colour) {
	
	
	var range, sel;
	if (window.getSelection) {

		// IE9 and non-IE
		try {
			if (!document.execCommand("BackColor", true, colour)) {
				makeEditableAndHighlight(colour);
			}
			
		} catch (ex) {
			makeEditableAndHighlight(colour)
		}

		//window.getSelection().removeAllRanges();
	} else if (document.selection && document.selection.createRange) {
		// IE <= 8 case
		document.execCommand('ForeColor', false, '0000FF');
		range = document.selection.createRange();
		range.execCommand("BackColor", true, colour);

	}

}

function navigateToId(el) {

	window.scroll(0, 0);
	var r = document.getElementById(el).getBoundingClientRect();
	//    alert(r.left);
	return r.left + '';
}

function surroundSelectedText(element, ids, type) {

	var sel, range;
	console.log("HighlightedString ::: surroundSelectedText() :: STEP 1" + 1);
	if (window.getSelection) {
		// IE9 and non-IE
console.log("HighlightedString ::: surroundSelectedText() :: STEP 2");
		sel = window.getSelection();
		if (sel.getRangeAt && sel.rangeCount) {
			console.log("HighlightedString ::: surroundSelectedText() :: STEP 3");
			range = sel.getRangeAt(0);
			//alert("hi"+range.toString()); 	
			//     	       element.appendChild( document.createTextNode(range.toString()) );
			element.appendChild(document.createTextNode(""));
			//element.setAttribute('style','background-color:red !important;');
			element.setAttribute('id', ids);
			element.setAttribute('class', type);
			console.log("HighlightedString ::: surroundSelectedText() :: STEP 4");
//			element.setstyle(backgroundColor:red);
			// range.deleteContents();
			range.insertNode(element);
			// Preserve the selection
			range = range.cloneRange();
			range.setStartAfter(element);
			range.collapse(true);
			console.log("HighlightedString ::: surroundSelectedText() :: STEP 5");
			sel.removeAllRanges();
			sel.addRange(range);
			console.log("HighlightedString ::: surroundSelectedText() :: STEP 6");
		}
	} else if (document.selection && document.selection.type != "Control") {
		// IE < 9
		console.log("HighlightedString ::: surroundSelectedText() :: STEP 7");
		var selRange = document.selection.createRange();
		element.appendChild(document.createTextNode(selRange.text));
		selRange.pasteHTML(element.outerHTML);
		console.log("HighlightedString ::: surroundSelectedText() :: STEP 8");
	}
	console.log("HighlightedString ::: surroundSelectedText() :: STEP 9");
}

function highlightid(ids, start, type) {
	
	var anchor = document.createElement("span");

	anchor.name = name;
	if (type === "audio") {
//		alert("Type"+type);
		surroundSelectedText(anchor, ids, "highlight-lk");
	}
	else if(type === "note"|| type === "note_tm"){
		
		surroundSelectedText(anchor, ids, "highlight-tk");
	}
	else if (type === "video") {
		surroundSelectedText(anchor, ids, "highlight-yk");
	} else {

		surroundSelectedText(anchor, ids, "highlight-ck");
	}

}

function selectAndHighlightRange(id, before, after) {
	setSelectionRange(document.body, before, after);
	highlight("yellow");
	//    highlightid("yellow");

}

function removehighlight(colour) {
	var range, sel;
	if (window.getSelection) {
		// IE9 and non-IE
		try {
			if (!document.execCommand("BackColor", true, colour)) {
				makeEditableAndHighlight(colour);
			}
		} catch (ex) {
			makeEditableAndHighlight(colour)
		}
	} else if (document.selection && document.selection.createRange) {
		// IE <= 8 case
		range = document.selection.createRange();
		range.execCommand("BackColor", true, colour);
	}
	//    
	//
	//    "<style>.note-lk{position: relative; }.note-lk:after { content: ' '; position: absolute; display: block; background: url("
	//   				+ note
	//   				+ ") ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.audio-lk{position: relative; }.audio-lk:after { content: ' '; position: absolute; display: block; background: url("
	//   				+ audio
	//   				+ ") ; top: -15px;left: 0px;z-index: 9999; width: 21px; height: 20px; }.video-lk{position: relative; }.video-lk:after { content: ' '; position: absolute; display: block; background: url("
	//   				+ video
	//   				+ ") ; top: -15px;left: 0px;z-index: 9999; width: 25px; height: 16px; }</style>";
	//   (06:54:43  IST) Vengatesan.R:
	//   	icon = "a.removeAttribute('class', 'note-lk');";
	//   (06:55:05  IST) Vengatesan.R:
	//   icon = "element.setAttribute('class', 'highlight-lk');";
}
