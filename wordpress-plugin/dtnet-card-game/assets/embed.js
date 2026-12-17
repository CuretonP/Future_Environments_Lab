/* DTNET+ card game embed: invite links and the full-screen button */
(function () {
	// An invite link is the page address plus #table-name: hand the table name to the game
	if (location.hash.length > 1) {
		document.querySelectorAll('.dtnet-cg iframe[data-src]').forEach(function (f) {
			f.src = f.getAttribute('data-src') + location.hash;
		});
	}
	document.addEventListener('click', function (e) {
		var b = e.target.closest && e.target.closest('.dtnet-cg__fs');
		if (!b) return;
		var box = document.getElementById(b.getAttribute('data-target'));
		var frame = box && box.querySelector('.dtnet-cg__frame');
		if (!frame) return;
		var go = frame.requestFullscreen || frame.webkitRequestFullscreen;
		if (go) {
			try { var p = go.call(frame); if (p && p.catch) p.catch(function () {}); } catch (err) {}
		} else {
			window.open(box.querySelector('iframe').src, '_blank', 'noopener');   // older iPhones: open on its own
		}
	});
})();
