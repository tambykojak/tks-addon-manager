import { useEffect, useState } from "react";
import { convertFileSrc } from "@tauri-apps/api/core";
import type { AddonInfo } from "./api";
import { inlineMarkdown, Markdown } from "./markdown";

export function AddonDetail({ addon }: { addon: AddonInfo }) {
  const [view, setView] = useState<"about" | "releases">("about");
  const [picked, setPicked] = useState<string | null>(null);
  const release = addon.releases.find((item) => item.version === picked) ?? null;

  if (view === "releases") {
    return (
      <div className="expand-panel">
        <button
          type="button"
          className="link back"
          onClick={() => {
            setView("about");
            setPicked(null);
          }}
        >
          About
        </button>
        <div className="releases">
          <div>
            <h3>Release notes</h3>
            {addon.releases.length === 0 ? (
              <p className="prompt">No release notes in tkam.config.</p>
            ) : (
              <ul className="version-list">
                {addon.releases.map((item) => (
                  <li key={item.version}>
                    <button
                      type="button"
                      className={item.version === picked ? "version on" : "version"}
                      aria-pressed={item.version === picked}
                      onClick={() => setPicked(item.version)}
                    >
                      {item.version}
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>
          <div className="release-notes">
            {release ? (
              <ul>
                {release.notes.map((note) => (
                  <li key={note}>{inlineMarkdown(note)}</li>
                ))}
              </ul>
            ) : (
              addon.releases.length > 0 && <p className="prompt">Choose a version.</p>
            )}
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="expand-panel">
      {addon.about ? (
        <Markdown source={addon.about} />
      ) : (
        <p className="prompt">No details in tkam.config.</p>
      )}
      <button type="button" className="link" onClick={() => setView("releases")}>
        Release notes
      </button>
    </div>
  );
}

/** Full-window view for one addon. Replaces the list until Back is pressed. */
export function AddonPage({ addon, onBack }: { addon: AddonInfo; onBack: () => void }) {
  useEffect(() => {
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") onBack();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onBack]);

  return (
    <div className="addon-page">
      <div className="addon-page-top">
        <button type="button" className="back-button" onClick={onBack} title="Back to addons (Esc)">
          ← Back to addons
        </button>
      </div>
      <header className="addon-page-header">
        {addon.iconPath ? (
          <img className="icon" src={convertFileSrc(addon.iconPath)} alt="" />
        ) : (
          <span className="icon placeholder" aria-hidden="true" />
        )}
        <div className="info">
          <span className="name">{addon.publicName}</span>
          {addon.oneLiner ? (
            <span className="one-liner">{addon.oneLiner}</span>
          ) : (
            <span className="one-liner missing">No one-liner in tkam.config.</span>
          )}
        </div>
      </header>
      <div className={addon.screenshotPath ? "addon-page-body" : "addon-page-body single"}>
        <AddonDetail key={addon.name} addon={addon} />
        {addon.screenshotPath && (
          <figure className="addon-shot">
            <img src={convertFileSrc(addon.screenshotPath)} alt={`${addon.publicName} screenshot`} />
          </figure>
        )}
      </div>
    </div>
  );
}
