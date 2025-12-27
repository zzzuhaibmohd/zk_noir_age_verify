fn main(age: Field, min_age: pub Field) {
    let age_u32: u32 = age as u32;
    let min_age_u32: u32 = min_age as u32;

    assert(age_u32 >= min_age_u32);
}

#[test]
fn test_age_is_equal_to_min_age() {
    main(18, 18);

}

#[test]

fn test_age_is_greater_than_min_age() {
    main(19, 18);
}

// #[test]
// fn test_age_is_less_than_min_age() {
//     main(17, 18);
// }