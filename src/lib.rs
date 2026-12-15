#[cfg(target_arch = "wasm32")]
mod browser;
pub mod computation;
pub mod decisions;
pub mod document;
pub mod questions;
pub mod support;

#[cfg(feature = "sky")]
pub mod data;
#[cfg(feature = "sky")]
pub mod gaussian;
#[cfg(feature = "sky")]
pub mod graph;
#[cfg(feature = "sky")]
pub mod infer;
#[cfg(feature = "sky")]
pub mod sky;
