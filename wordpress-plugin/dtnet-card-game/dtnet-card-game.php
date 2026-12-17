<?php
/**
 * Plugin Name:       DTNET+ Card Game
 * Description:       Puts the DTNET+ Societal Impacts of Digital Twins card game on any page or post. Use the "DTNET+ card game" block or the [dtnet_card_game] shortcode.
 * Version:           1.1.0
 * Requires at least: 6.3
 * Requires PHP:      7.4
 * Author:            DTNET+ Societal Impacts SIG
 * License:           GPL-2.0-or-later
 * Text Domain:       dtnet-card-game
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

define( 'DTNET_CG_VERSION', '1.1.0' );
define( 'DTNET_CG_OPTION', 'dtnet_card_game' );
define( 'DTNET_CG_QUERY', 'dtnet_card_game' );

/* ------------------------------------------------------------------ settings */

function dtnet_cg_settings() {
	$o = get_option( DTNET_CG_OPTION, array() );
	return wp_parse_args( is_array( $o ) ? $o : array(), array( 'server' => '' ) );
}

/** Accepts http(s) or ws(s) addresses of a game server; anything else is dropped. */
function dtnet_cg_clean_server( $url ) {
	$url = trim( (string) $url );
	if ( '' === $url ) {
		return '';
	}
	if ( ! preg_match( '#^(https?|wss?)://#i', $url ) ) {
		$url = 'https://' . $url;
	}
	$url = esc_url_raw( $url, array( 'http', 'https', 'ws', 'wss' ) );
	$host = wp_parse_url( $url, PHP_URL_HOST );
	return ( $url && $host ) ? untrailingslashit( $url ) : '';
}

add_action( 'admin_init', function () {
	register_setting( 'dtnet_cg', DTNET_CG_OPTION, array(
		'type'              => 'array',
		'sanitize_callback' => function ( $in ) {
			$server = dtnet_cg_clean_server( isset( $in['server'] ) ? $in['server'] : '' );
			if ( isset( $in['server'] ) && '' !== trim( $in['server'] ) && '' === $server ) {
				add_settings_error( DTNET_CG_OPTION, 'server', __( 'That multiplayer server address doesn\'t look like a web address, so it wasn\'t saved.', 'dtnet-card-game' ) );
			}
			return array( 'server' => $server );
		},
		'default'           => array( 'server' => '' ),
	) );
} );

add_action( 'admin_menu', function () {
	add_options_page( __( 'DTNET+ card game', 'dtnet-card-game' ), __( 'DTNET+ card game', 'dtnet-card-game' ), 'manage_options', 'dtnet-card-game', 'dtnet_cg_settings_page' );
} );

add_filter( 'plugin_action_links_' . plugin_basename( __FILE__ ), function ( $links ) {
	array_unshift( $links, '<a href="' . esc_url( admin_url( 'options-general.php?page=dtnet-card-game' ) ) . '">' . esc_html__( 'Settings', 'dtnet-card-game' ) . '</a>' );
	return $links;
} );

function dtnet_cg_settings_page() {
	if ( ! current_user_can( 'manage_options' ) ) {
		return;
	}
	$s = dtnet_cg_settings();
	?>
	<div class="wrap">
		<h1><?php esc_html_e( 'DTNET+ card game', 'dtnet-card-game' ); ?></h1>
		<?php settings_errors( DTNET_CG_OPTION ); ?>
		<h2><?php esc_html_e( 'Adding the game to a page', 'dtnet-card-game' ); ?></h2>
		<p><?php esc_html_e( 'In the block editor, add the "DTNET+ card game" block. Anywhere else, paste this shortcode:', 'dtnet-card-game' ); ?></p>
		<p><code>[dtnet_card_game]</code></p>
		<p><?php esc_html_e( 'Optional: align="full" makes the game as wide as the screen (align="none" keeps it to the text column), height="720" sets a fixed height in pixels instead of keeping the 16:9 shape, and fullscreen="no" hides the full-screen button.', 'dtnet-card-game' ); ?></p>
		<p><a href="<?php echo esc_url( dtnet_cg_play_url() ); ?>" target="_blank" rel="noopener"><?php esc_html_e( 'Open the game on its own', 'dtnet-card-game' ); ?></a></p>

		<form method="post" action="options.php">
			<?php settings_fields( 'dtnet_cg' ); ?>
			<h2><?php esc_html_e( 'Multiplayer', 'dtnet-card-game' ); ?></h2>
			<p><?php esc_html_e( 'Leave this empty and the game is single-player: each visitor\'s boards are saved in their own browser.', 'dtnet-card-game' ); ?></p>
			<p><?php esc_html_e( 'For shared tables, run the DTNET+ multiplayer server (Node.js) somewhere and enter its address here. WordPress hosting can\'t run that server itself. If this site uses https, the server must use https too.', 'dtnet-card-game' ); ?></p>
			<table class="form-table" role="presentation">
				<tr>
					<th scope="row"><label for="dtnet-cg-server"><?php esc_html_e( 'Multiplayer server address', 'dtnet-card-game' ); ?></label></th>
					<td>
						<input name="<?php echo esc_attr( DTNET_CG_OPTION ); ?>[server]" id="dtnet-cg-server" type="url" class="regular-text" placeholder="https://cards.example.org" value="<?php echo esc_attr( $s['server'] ); ?>">
						<p class="description"><?php esc_html_e( 'For example https://cards.example.org. If the server is offline, the game falls back to single-player.', 'dtnet-card-game' ); ?></p>
					</td>
				</tr>
			</table>
			<?php submit_button(); ?>
		</form>
	</div>
	<?php
}

/* ------------------------------------------------------------ the game page */

/** The address of the game page itself (what the embedded frame loads). */
function dtnet_cg_play_url( $page_id = 0 ) {
	$args = array( DTNET_CG_QUERY => 'play' );
	if ( $page_id ) {
		$args['from'] = (int) $page_id;
	}
	return add_query_arg( $args, home_url( '/' ) );
}

add_filter( 'query_vars', function ( $vars ) {
	$vars[] = DTNET_CG_QUERY;
	return $vars;
} );

add_action( 'template_redirect', function () {
	if ( 'play' !== get_query_var( DTNET_CG_QUERY ) ) {
		return;
	}
	$file = plugin_dir_path( __FILE__ ) . 'game/index.html';
	$html = file_exists( $file ) ? file_get_contents( $file ) : false; // phpcs:ignore WordPress.WP.AlternativeFunctions.file_get_contents_file_get_contents
	if ( false === $html ) {
		wp_die( esc_html__( 'The DTNET+ card game files are missing. Please reinstall the plugin.', 'dtnet-card-game' ) );
	}

	$s     = dtnet_cg_settings();
	$share = '';
	$from  = isset( $_GET['from'] ) ? absint( $_GET['from'] ) : 0; // phpcs:ignore WordPress.Security.NonceVerification.Recommended
	if ( $from && 'publish' === get_post_status( $from ) ) {
		$share = get_permalink( $from );
	}
	$config = array( 'DTNET_STATIC' => '' === $s['server'] );
	if ( '' !== $s['server'] ) {
		$config['DTNET_SERVER'] = $s['server'];
	}
	if ( $share ) {
		$config['DTNET_SHARE_URL'] = $share;
	}
	/**
	 * The "Back to <site>" button on the game's menu. Return an empty url from the
	 * dtnet_card_game_back_link filter to hide it, or change the label or address.
	 */
	$back = apply_filters( 'dtnet_card_game_back_link', array(
		/* translators: %s: the site's name */
		'label' => sprintf( __( 'Back to %s', 'dtnet-card-game' ), wp_specialchars_decode( get_bloginfo( 'name' ), ENT_QUOTES ) ),
		'url'   => home_url( '/' ),
	) );
	if ( is_array( $back ) && ! empty( $back['url'] ) ) {
		$config['DTNET_BACK_URL']   = esc_url_raw( $back['url'] );
		$config['DTNET_BACK_LABEL'] = isset( $back['label'] ) ? wp_strip_all_tags( $back['label'] ) : __( 'Back to website', 'dtnet-card-game' );
	}
	$js = '';
	foreach ( $config as $k => $v ) {
		$js .= 'window.' . $k . '=' . wp_json_encode( $v ) . ';';
	}

	// relative paths in the game resolve to the plugin's game folder
	$base = esc_url( plugins_url( 'game/', __FILE__ ) );
	$html = preg_replace( '#<head>#i', "<head>\n<base href=\"" . $base . '">', $html, 1 );
	$html = str_replace( '<script src="data.js"></script>', '<script>' . $js . "</script>\n<script src=\"data.js\"></script>", $html );
	$html = preg_replace( '#<script src="([a-z/._-]+\.js)"></script>#i', '<script src="$1?ver=' . DTNET_CG_VERSION . '"></script>', $html );

	status_header( 200 );
	nocache_headers();
	header( 'Content-Type: text/html; charset=utf-8' );
	header( 'X-Frame-Options: SAMEORIGIN' );
	header( 'X-Robots-Tag: noindex' );
	echo $html; // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped -- the plugin's own static page, with escaped values injected
	exit;
} );

/* ------------------------------------------------------- shortcode and block */

function dtnet_cg_render( $atts = array() ) {
	$atts = shortcode_atts( array(
		'height'     => '',
		'fullscreen' => 'yes',
		'align'      => 'wide',
	), $atts, 'dtnet_card_game' );

	static $n = 0;
	$n++;
	$id     = 'dtnet-cg-' . $n;
	$height = absint( $atts['height'] );
	$style  = $height ? 'height:' . $height . 'px;aspect-ratio:auto' : '';
	$src    = dtnet_cg_play_url( get_the_ID() );
	$fs     = 'no' !== strtolower( (string) $atts['fullscreen'] );
	$align  = in_array( $atts['align'], array( 'wide', 'full' ), true ) ? ' align' . $atts['align'] : '';

	wp_enqueue_style( 'dtnet-card-game', plugins_url( 'assets/embed.css', __FILE__ ), array(), DTNET_CG_VERSION );
	wp_enqueue_script( 'dtnet-card-game', plugins_url( 'assets/embed.js', __FILE__ ), array(), DTNET_CG_VERSION, true );

	ob_start();
	?>
	<div class="dtnet-cg<?php echo esc_attr( $align ); ?>" id="<?php echo esc_attr( $id ); ?>">
		<div class="dtnet-cg__frame" style="<?php echo esc_attr( $style ); ?>">
			<iframe data-src="<?php echo esc_url( $src ); ?>" src="<?php echo esc_url( $src ); ?>" title="<?php esc_attr_e( 'DTNET+ Societal Impacts card game', 'dtnet-card-game' ); ?>" allow="fullscreen; clipboard-write" allowfullscreen loading="lazy"></iframe>
		</div>
		<?php if ( $fs ) : ?>
			<p class="dtnet-cg__bar"><button type="button" class="dtnet-cg__fs" data-target="<?php echo esc_attr( $id ); ?>"><?php esc_html_e( 'Full screen', 'dtnet-card-game' ); ?></button></p>
		<?php endif; ?>
	</div>
	<?php
	return ob_get_clean();
}
add_shortcode( 'dtnet_card_game', 'dtnet_cg_render' );

add_action( 'init', function () {
	wp_register_script(
		'dtnet-card-game-block',
		plugins_url( 'assets/block.js', __FILE__ ),
		array( 'wp-blocks', 'wp-element', 'wp-block-editor', 'wp-components', 'wp-i18n' ),
		DTNET_CG_VERSION,
		true
	);
	wp_localize_script( 'dtnet-card-game-block', 'DTNET_CG', array( 'cover' => plugins_url( 'game/ui/cover.webp', __FILE__ ) ) );
	register_block_type( 'dtnet/card-game', array(
		'api_version'     => 3,
		'title'           => __( 'DTNET+ card game', 'dtnet-card-game' ),
		'category'        => 'embed',
		'icon'            => 'games',
		'description'     => __( 'The DTNET+ Societal Impacts of Digital Twins card game.', 'dtnet-card-game' ),
		'editor_script'   => 'dtnet-card-game-block',
		'attributes'      => array(
			'height'     => array( 'type' => 'number', 'default' => 0 ),
			'fullscreen' => array( 'type' => 'boolean', 'default' => true ),
			'align'      => array( 'type' => 'string', 'default' => 'wide' ),
		),
		'supports'        => array( 'align' => array( 'wide', 'full' ), 'html' => false ),
		'render_callback' => function ( $attr ) {
			$inner = dtnet_cg_render( array(
				'height'     => empty( $attr['height'] ) ? '' : (int) $attr['height'],
				'fullscreen' => empty( $attr['fullscreen'] ) ? 'no' : 'yes',
				'align'      => 'none',
			) );
			return '<div ' . get_block_wrapper_attributes() . '>' . $inner . '</div>';
		},
	) );
} );
