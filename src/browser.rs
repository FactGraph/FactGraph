//! Single-request ABI for a Web Worker. No allocator or Rust object ownership
//! crosses the boundary. Write UTF-8 into input()[..capacity()], call run(n),
//! and copy output()[..length()] from the (possibly grown) memory.
//! A nonzero status returns an explanatory string instead of JSON.

use crate::document::Document;
use std::cell::RefCell;

const SIZE: usize = 16 * 1024;

thread_local! {
    static SOURCE: RefCell<[u8; SIZE]> = const { RefCell::new([0; SIZE]) };
    static RESPONSE: RefCell<Vec<u8>> = const { RefCell::new(Vec::new()) };
}

#[unsafe(no_mangle)]
pub extern "C" fn capacity() -> usize {
    SIZE
}

#[unsafe(no_mangle)]
pub extern "C" fn input() -> *mut u8 {
    SOURCE.with_borrow_mut(|s| s.as_mut_ptr())
}

#[unsafe(no_mangle)]
pub extern "C" fn output() -> *const u8 {
    RESPONSE.with_borrow(|r| r.as_ptr())
}

#[unsafe(no_mangle)]
pub extern "C" fn length() -> usize {
    RESPONSE.with_borrow(|r| r.len())
}

fn read(n: usize) -> Result<Vec<u8>, String> {
    let doc = SOURCE.with_borrow(|s| {
        let bytes = s.get(..n).ok_or("Use at most 16 KiB of text.")?;
        let text = std::str::from_utf8(bytes).map_err(|_| "Use UTF-8 text.")?;
        if text
            .lines()
            .map(str::trim)
            .filter(|s| !s.is_empty() && !s.starts_with('#'))
            .count()
            > 96
        {
            return Err("The browser accepts up to 96 statements.".to_string());
        }
        Document::parse(text)
    })?;
    if doc.leaf_count() > 12 {
        return Err("Use at most 12 observations and assumptions combined in the browser.".into());
    }
    let value = doc.reading()?;
    if value.snapshot.claims.is_empty() {
        return Err("Add a claim or a task to check.".into());
    }
    let json = serde_json::to_vec(&value).map_err(|e| e.to_string())?;
    if json.len() > 1024 * 1024 {
        return Err(
            "This argument has too many explanations to display. Try a smaller part.".into(),
        );
    }
    Ok(json)
}

#[unsafe(no_mangle)]
pub extern "C" fn run(n: usize) -> u32 {
    let (status, bytes) = match read(n) {
        Ok(json) => (0, json),
        Err(error) => (1, error.into_bytes()),
    };
    RESPONSE.with_borrow_mut(|r| *r = bytes);
    status
}
