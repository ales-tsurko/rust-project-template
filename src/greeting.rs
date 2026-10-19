/// Create a greeting while preserving the supplied name.
pub fn greet(name: &str) -> String {
    format!("Hello, {name}!")
}

#[cfg(test)]
mod tests {
    use crate::greeting::greet;

    #[test]
    fn preserves_unicode_and_whitespace() {
        assert_eq!(greet("  世界  "), "Hello,   世界  !");
    }
}
