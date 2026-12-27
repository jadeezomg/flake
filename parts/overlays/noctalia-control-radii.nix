# Noctalia 5.8.0 draws toggles, sliders, range sliders, and scrollbars with
# fixed half-height radii, so [shell].corner_radius_scale = 0.0 leaves them
# rounded. Upstream issue #5322 is open; PR #5323 applied Style::scaledRadius()
# to the track, fill, and thumb radii but was closed unmerged.
#
# Verified 2026-12-27 against noctalia 5.8.0 (tack rev 7556780).
{
  expiry,
  lib,
}:
_final: prev: {
  noctalia =
    expiry.recheckWhen
      {
        stale = lib.versionAtLeast prev.noctalia.version "5.10";
        reason = "noctalia reached 5.10 (control-radius patch verified needed at 5.8.0); check https://github.com/noctalia-dev/noctalia/issues/5322 and drop this overlay if toggles/sliders follow corner_radius_scale.";
      }
      (
        prev.noctalia.overrideAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace lib/ui/controls/toggle.cpp \
              --replace-fail 'setRadius((m_thumbSize + (m_inset * 2.0F)) * 0.5F);' \
                             'setRadius(Style::scaledRadius((m_thumbSize + (m_inset * 2.0F)) * 0.5F));'
            substituteInPlace lib/ui/controls/toggle.cpp \
              --replace-fail 'thumbStyle.radius = m_thumbSize * 0.5F;' \
                             'thumbStyle.radius = Style::scaledRadius(m_thumbSize * 0.5F);'
            substituteInPlace lib/ui/controls/slider.cpp \
              --replace-fail 'auto trackStyle = solidStyle(trackColor, m_trackHeight * 0.5F);' \
                             'auto trackStyle = solidStyle(trackColor, Style::scaledRadius(m_trackHeight * 0.5F));'
            substituteInPlace lib/ui/controls/slider.cpp \
              --replace-fail 'auto fillStyle = solidStyle(fillColor, m_trackHeight * 0.5F);' \
                             'auto fillStyle = solidStyle(fillColor, Style::scaledRadius(m_trackHeight * 0.5F));'
            substituteInPlace lib/ui/controls/slider.cpp \
              --replace-fail 'auto thumbStyle = solidStyle(thumbColor, m_thumbSizePx * 0.5F);' \
                             'auto thumbStyle = solidStyle(thumbColor, Style::scaledRadius(m_thumbSizePx * 0.5F));'
            substituteInPlace lib/ui/controls/range_slider.cpp \
              --replace-fail 'm_track->setStyle(solidStyle(trackColor, m_trackHeight * 0.5F));' \
                             'm_track->setStyle(solidStyle(trackColor, Style::scaledRadius(m_trackHeight * 0.5F)));'
            substituteInPlace lib/ui/controls/range_slider.cpp \
              --replace-fail 'm_fill->setStyle(solidStyle(fillColor, m_trackHeight * 0.5F));' \
                             'm_fill->setStyle(solidStyle(fillColor, Style::scaledRadius(m_trackHeight * 0.5F)));'
            substituteInPlace lib/ui/controls/range_slider.cpp \
              --replace-fail 'auto thumbStyle = solidStyle(thumbColor, m_thumbSizePx * 0.5F);' \
                             'auto thumbStyle = solidStyle(thumbColor, Style::scaledRadius(m_thumbSizePx * 0.5F));'
            substituteInPlace lib/ui/controls/scrollbar.cpp \
              --replace-fail 'const float radius = thickness() * 0.5F;' \
                             'const float radius = Style::scaledRadius(thickness() * 0.5F);'
          '';
        })
      );
}
