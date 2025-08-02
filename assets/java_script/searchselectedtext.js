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

function setselectionrange(el, searchtext) {

	var range = document.createRange();
	range.selectNodeContents(el);
	var textNodes = getTextNodesIn(el);
	var foundStart = false;
	var charCount = 0, endCharCount;
	for ( var i = 0, textNode; textNode = textNodes[i++];) {
		endCharCount = charCount + textNode.length;
		// alert('endCharCount'+endCharCount);
		var nodevalue = textNode.nodeValue.toLowerCase();

		var stextoccurance = (nodevalue.split(searchtext).length - 1);
		// alert('stextoccurance'+stextoccurance);
		var startnodevalue = 0;
		for ( var j = 0; stextoccurance >= 0; stextoccurance--) {

			if (nodevalue.indexOf(searchtext) >= 0) {
				var start = (startnodevalue + nodevalue.indexOf(searchtext));

				if (start >= 0) {
					range.setStart(textNode, start);
					// alert(''+textNode.nodeValue.toLowerCase().indexOf(searchtext));
					if (endCharCount > (start + searchtext.length))
						range.setEnd(textNode, (start + searchtext.length));

					var sel = window.getSelection();
					sel.removeAllRanges();
					sel.addRange(range);
					var r = range.getBoundingClientRect();
					window.interface.logRect(r.left, r.top, r.right, r.bottom);
					window.interface.setxy(r.left);

					sel.removeAllRanges();
					var textat = nodevalue.indexOf(searchtext);
					var textendat = textat + searchtext.length;
					var resulttext;
					if ((textat - 10) <= 0) {
						resulttext = nodevalue.substring(0, textendat);
					} else {
						resulttext = nodevalue.substring((textat - 10),
								textendat);
					}
					if (nodevalue.length > (textendat + 10)) {
						resulttext = resulttext
								+ nodevalue.substring(textendat,
										(textendat + 10))
					} else {
						resulttext = resulttext
								+ nodevalue.substring(textendat,
										nodevalue.length)
					}
					resulttext = resulttext.replace(/(\r\n|\n|\r)/gm, "");
					window.interface.setSearchTxt(resulttext);
					nodevalue = nodevalue.substring((nodevalue
							.indexOf(searchtext) + searchtext.length),
							nodevalue.length)
					// highlight("yellow");
					// highlightid('search'+start,start);
					// alert('id = search'+start);
				}

			}
		}
		charCount = endCharCount;
	}
	window.interface.chapterFinished();

}

/*
 * function surroundSelectedText(element,ids) { var sel, range; if
 * (window.getSelection) { // IE9 and non-IE
 * 
 * sel = window.getSelection(); if (sel.getRangeAt && sel.rangeCount) { range =
 * sel.getRangeAt(0);
 * 
 * //alert("surroundSelectedText"+range.startOffset); // element.appendChild(
 * document.createTextNode(range.toString()) ); element.appendChild(
 * document.createTextNode("") );
 * //element.setAttribute('style','background-color:red !important;');
 * element.setAttribute('id',ids); //alert('id == '+ids); //
 * range.deleteContents();
 * 
 * range.insertNode(element); // Preserve the selection range =
 * range.cloneRange(); range.setStartAfter(element); range.collapse(true);
 * sel.removeAllRanges(); sel.addRange(range);
 *  } } else if (document.selection && document.selection.type != "Control") { //
 * IE < 9 var selRange = document.selection.createRange(); element.appendChild(
 * document.createTextNode(selRange.text) );
 * selRange.pasteHTML(element.outerHTML); } //var r =
 * document.getElementById(ids).getBoundingClientRect();
 * 
 * 
 * 
 *  } function makeEditableAndHighlight(colour,textcolor) { var range, sel =
 * window.getSelection(); if (sel.rangeCount && sel.getRangeAt) { range =
 * sel.getRangeAt(0); //alert("makeEditableAndHighlight"+range.endOffset); }
 * document.designMode = "on"; if (range) { // sel.removeAllRanges();
 * sel.addRange(range); // alert(sel.addRange(range));
 *  } // Use HiliteColor since some browsers apply BackColor to the whole block
 * if (!document.execCommand("HiliteColor", true, colour)) {
 * document.execCommand("BackColor", true, colour); }
 * 
 * document.designMode = "off"; }
 * 
 * function highlight(colour) { var range, sel; if (window.getSelection) {
 *  // IE9 and non-IE try { if (!document.execCommand("BackColor", true,
 * colour)) { makeEditableAndHighlight(colour); }
 *  } catch (ex) { makeEditableAndHighlight(colour) }
 * 
 * //window.getSelection().removeAllRanges(); } else if (document.selection &&
 * document.selection.createRange) { // IE <= 8 case
 * document.execCommand('ForeColor', false, '0000FF'); range =
 * document.selection.createRange(); range.execCommand("BackColor", true,
 * colour);
 *  }
 *  } function highlightid(ids,start) {
 * 
 * var anchor = document.createElement("span"); anchor.name = name;
 * surroundSelectedText(anchor,ids); }
 */
function getsearchtext() {
	setselectionrange(document.body, window.interface.getSearchDone());
}
// getsearchtext();
setTimeout(getsearchtext, 1000);
/*
 * window.onload = function(){ var button = document.createElement("button");
 * button.id = "test"; button.innerHTML = "Test";
 * button.addEventListener("click", function() { alert("hello"); }); var body =
 * document.body; body.appendChild(button); }
 */
