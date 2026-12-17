/* "DTNET+ card game" block for the block editor (no build step needed) */
(function (wp) {
	var el = wp.element.createElement;
	var __ = wp.i18n.__;
	var be = wp.blockEditor, c = wp.components;

	wp.blocks.registerBlockType('dtnet/card-game', {
		apiVersion: 3,
		title: __('DTNET+ card game', 'dtnet-card-game'),
		icon: 'games',
		category: 'embed',
		attributes: {
			height: { type: 'number', default: 0 },
			fullscreen: { type: 'boolean', default: true },
			align: { type: 'string', default: 'wide' }
		},
		supports: { align: ['wide', 'full'], html: false },
		edit: function (props) {
			var a = props.attributes;
			return el('div', be.useBlockProps(),
				el(be.InspectorControls, null,
					el(c.PanelBody, { title: __('Game settings', 'dtnet-card-game') },
						el(c.ToggleControl, {
							label: __('Show the full-screen button', 'dtnet-card-game'),
							checked: a.fullscreen,
							onChange: function (v) { props.setAttributes({ fullscreen: v }); }
						}),
						el(c.TextControl, {
							type: 'number', min: 0,
							label: __('Fixed height in pixels (0 keeps the 16:9 shape)', 'dtnet-card-game'),
							value: a.height || 0,
							onChange: function (v) { props.setAttributes({ height: Math.max(0, parseInt(v, 10) || 0) }); }
						})
					)
				),
				el('div', {
					style: {
						aspectRatio: a.height ? 'auto' : '16 / 9', height: a.height ? a.height + 'px' : undefined,
						background: '#204e5b url(' + (window.DTNET_CG ? DTNET_CG.cover : '') + ') center / contain no-repeat',
						borderRadius: '8px', display: 'flex', alignItems: 'flex-end', justifyContent: 'center', padding: '16px'
					}
				},
					el('span', { style: { background: '#fff', color: '#204e5b', borderRadius: '999px', padding: '6px 14px', fontSize: '14px' } },
						__('DTNET+ card game: plays here when the page is published or previewed', 'dtnet-card-game'))
				)
			);
		},
		save: function () { return null; }
	});
})(window.wp);
