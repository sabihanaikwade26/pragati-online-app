/* Automatically start execution after 1 second */
setTimeout(search, 1000);

function search() {
	setselectionrange(document.body, window.interface.getSearchText());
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

function setselectionrange(parent, searchText) {
	var range = document.createRange();
	range.selectNodeContents(parent);

	var textNodes = getTextNodesIn(parent);
	var foundStart = false;
	var charCount = 0, endCharCount;
	for ( var i = 0, textNode; textNode = textNodes[i++];) {
		endCharCount = charCount + textNode.length;
		var nodevalue = textNode.nodeValue.toLowerCase();

		var stextoccurance = (nodevalue.split(searchText).length - 1);
		var startnodevalue = 0;
		for ( var j = 0; stextoccurance >= 0; stextoccurance--) {
			if (nodevalue.indexOf(searchText) >= 0) {
				var start = (startnodevalue + nodevalue.indexOf(searchText));

				if (start >= 0) {
					range.setStart(textNode, start);
					if (endCharCount > (start + searchText.length))
						range.setEnd(textNode, (start + searchText.length));

					var sel = window.getSelection();
					sel.removeAllRanges();
					sel.addRange(range);
					var r = range.getBoundingClientRect();

					sel.removeAllRanges();
					var textat = nodevalue.indexOf(searchText);
					var textendat = textat + searchText.length;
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
					resulttext = "... "
							+ resulttext.replace(/(\r\n|\n|\r)/gm, "") + " ...";
					resulttext = resulttext.replace(searchText,
							"<b><font color='#dc4d3e'>" + searchText
									+ "</font></b>");
					// resulttext = resulttext.replace(searchText, "<b><font
					// color='#0000EE'>" + searchText + "</font></b>");

					window.interface.addToSearchList(resulttext);
					nodevalue = nodevalue.substring((nodevalue
							.indexOf(searchText) + searchText.length),
							nodevalue.length)
				}
			}
		}
		charCount = endCharCount;
	}

	window.interface.chapterSearchCompleted();
}