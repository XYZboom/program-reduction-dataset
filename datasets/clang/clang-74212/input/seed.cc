struct Cat { };
struct Dog {
    operator Cat();
    operator Cat&() = delete;
};
Cat const& r = Dog{};