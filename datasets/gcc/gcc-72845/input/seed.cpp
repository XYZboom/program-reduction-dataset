#include <cstddef>
#include <type_traits>
#include <utility>

namespace strict_variant {
namespace detail {

/***
 * Self contained implementation of 'std::max' of a predicate over a list of
 * arguments
 * by Jarryd Beck
 */
template <template <typename> class Size, typename SoFar, typename... Args>
struct max_helper;

template <template <typename> class Size, typename SoFar>
struct max_helper<Size, SoFar> {
  static constexpr decltype(Size<SoFar>::value) value = Size<SoFar>::value;
  typedef SoFar type;
};

template <template <typename> class Size, typename SoFar, typename Next, typename... Args>
struct max_helper<Size, SoFar, Next, Args...> {
private:
  typedef typename std::conditional<(Size<Next>::value > Size<SoFar>::value),
                                    max_helper<Size, Next, Args...>,
                                    max_helper<Size, SoFar, Args...>>::type m_next;

public:
  static constexpr decltype(Size<SoFar>::value) value = m_next::value;

  typedef typename m_next::type type;
};
} // end namespace detail

namespace mpl {
template <template <typename> class Size, typename... Args>
struct max;

template <template <typename> class Size, typename First, typename... Args>
struct max<Size, First, Args...> {
private:
  typedef decltype(Size<First>::value) m_size_type;
  typedef detail::max_helper<Size, First, Args...> m_helper;

public:
  static constexpr m_size_type value = m_helper::value;
  typedef typename m_helper::type type;
};
} // end namespace mpl
} // end namespace strict_variant

/***
 * Some C++14 traits that are backported
 */

namespace strict_variant {
namespace mpl {

template <typename T>
using decay_t = typename std::decay<T>::type;

template <bool b, typename U = void>
using enable_if_t = typename std::enable_if<b, U>::type;

/***
 * Attempt to help out msvc...
 *

template<bool B, class T = void>
struct enable_if {};

template<class T>
struct enable_if<true, T> { typedef T type; };

template <bool b, typename U = void>
using enable_if_t = typename enable_if<b, U>::type;

 */

// Modified version of std::common_type

// Support: Need a std::decay which allows l-value references to pass through
template <class T>
using mini_decay_t =
  typename std::conditional<std::is_lvalue_reference<T>::value, T, decay_t<T>>::type;

// Our version of common_type uses mini_decay instead of decay
template <typename T, typename... Ts>
struct common_return_type;

template <typename T>
struct common_return_type<T> {
  using type = mini_decay_t<T>;
};

template <typename T1, typename T2>
struct common_return_type<T1, T2> {
  using type = mini_decay_t<decltype(true ? std::declval<T1>() : std::declval<T2>())>;
};

template <typename T1, typename T2, typename T3, typename... Ts>
struct common_return_type<T1, T2, T3, Ts...> {
  using type =
    typename common_return_type<typename common_return_type<T1, T2>::type, T3, Ts...>::type;
};

template <typename T, typename... Ts>
using common_return_type_t = typename common_return_type<T, Ts...>::type;

// This is not actually standard, oh well

template <typename T>
struct is_nothrow_copy_constructible : std::is_nothrow_constructible<T, const T &> {};

} // end namespace mpl
} // end namsepace strict_variant

namespace strict_variant {
namespace mpl {

// Poor man's boost::mpl::vector.
template <class... Ts>
struct TypeList {
  static constexpr int size = sizeof...(Ts);
};

template <class List, class T>
struct Append;

template <class... Ts, class T>
struct Append<TypeList<Ts...>, T> {
  typedef TypeList<Ts..., T> type;
};

/***
 * Some metafunctions for working with typelists
 */

// Metafunction Concat: Concatenate two typelists
template <typename L, typename R>
struct Concat;

template <typename... TL, typename... TR>
struct Concat<TypeList<TL...>, TypeList<TR...>> {
  typedef TypeList<TL..., TR...> type;
};

template <typename L, typename R>
using Concat_t = typename Concat<L, R>::type;

// Metafunction Split: Split a typelist at a particular index
template <int i, typename TL>
struct Split;

template <int k, typename... TL>
struct Split<k, TypeList<TL...>> {
private:
  typedef Split<k / 2, TypeList<TL...>> FirstSplit;
  typedef Split<k - k / 2, typename FirstSplit::R> SecondSplit;

public:
  typedef Concat_t<typename FirstSplit::L, typename SecondSplit::L> L;
  typedef typename SecondSplit::R R;
};

template <typename T, typename... TL>
struct Split<0, TypeList<T, TL...>> {
  typedef TypeList<> L;
  typedef TypeList<T, TL...> R;
};

template <typename T, typename... TL>
struct Split<1, TypeList<T, TL...>> {
  typedef TypeList<T> L;
  typedef TypeList<TL...> R;
};

template <int k>
struct Split<k, TypeList<>> {
  typedef TypeList<> L;
  typedef TypeList<> R;
};

// Metafunction Subdivide: Split a typelist into two roughly equal typelists
template <typename TL>
struct Subdivide : Split<TL::size / 2, TL> {};

/***
 * Index_At metafunction
 * Based this on Subdivide, in order to reduce recursion depth
 */
template <typename T, std::size_t i, typename Enable = void>
struct Index_At_s;

// Prevent out of bounds
template <typename T>
struct Index_At_s<TypeList<T>, 0> {
  using type = T;
};

template <typename TL, std::size_t i>
struct Index_At_s<TL, i, typename std::enable_if<(TL::size >= 2 && i < TL::size / 2)>::type> {
  using type = typename Index_At_s<typename Subdivide<TL>::L, i>::type;
};

template <typename TL, std::size_t i>
struct Index_At_s<TL, i, typename std::enable_if<(TL::size >= 2 && TL::size / 2 <= i
                                                  && i < TL::size)>::type> {
  using type = typename Index_At_s<typename Subdivide<TL>::R, i - (TL::size / 2)>::type;
};

template <typename T, std::size_t i>
using Index_At = typename Index_At_s<T, i>::type;

/***
 * Back_Of metafunction
 */
template <typename T>
struct Back_Of_s;

template <typename T, typename... Ts>
struct Back_Of_s<TypeList<T, Ts...>> : Index_At<TypeList<T, Ts...>, sizeof...(Ts)> {};

template <typename T>
using Back_Of = Back_Of_s<T>;

/***
 * typelist_fwd metafunction
 * Pass the members of a typelist to a variadic template
 */
template <template <class...> class, typename TL>
struct typelist_fwd;

template <template <class...> class F, typename... Ts>
struct typelist_fwd<F, TypeList<Ts...>> {
  using type = F<Ts...>;
};

/***
 * conjunction metafunction
 * Takes a typelist of `std::integral_constant<bool, b>` and returns their &&
 */

template <typename... TL>
struct conjunction;

template <>
struct conjunction<TypeList<>> : std::true_type {};

template <typename... Types>
struct conjunction<TypeList<std::integral_constant<bool, true>, Types...>> : conjunction<TypeList<Types...>> {};

template <typename... Types>
struct conjunction<TypeList<std::integral_constant<bool, false>, Types...>> : std::false_type {};

} // end namespace mpl
} // end namespace strict_variant

namespace strict_variant {
namespace mpl {

template <unsigned... us>
struct ulist {
  static constexpr std::size_t size = sizeof...(us);
};

// Append
template <typename UL, unsigned u>
struct append;

template <unsigned u, unsigned... us>
struct append<ulist<us...>, u> {
  using type = ulist<us..., u>;
};

template <typename UL, unsigned u>
using append_t = typename append<UL, u>::type;

// Count function
template <std::size_t n>
struct count {
  using type = append_t<typename count<n - 1>::type, n - 1>;
};

template <>
struct count<0> {
  using type = ulist<>;
};

template <std::size_t n>
using count_t = typename count<n>::type;

// map function
template <template <unsigned> class F, typename TL>
struct ulist_map;

template <template <unsigned> class F, unsigned... us>
struct ulist_map<F, ulist<us...>> {
  using type = mpl::TypeList<typename F<us>::type...>;
};

} // end namespace mpl
} // end namespace strict_variant

namespace strict_variant {

template <typename First, typename... Types>
class variant;

} // end namespace strict_variant

namespace strict_variant {

namespace detail {

/// Function which evaluates a visitor against a variant's internals
/// Reinteprets the "storage" as a value of type T or const T,
/// then applies the visitor object.
template <unsigned index, typename Internal, typename Storage, typename Visitor>
auto
visitor_caller(Storage && storage, Visitor && visitor) noexcept(noexcept(std::forward<Visitor>(std::declval<Visitor>())(
    std::forward<Storage>(std::declval<Storage>()).template get_value<index>(Internal()))))
  -> decltype(std::forward<Visitor>(std::declval<Visitor>())(
    std::forward<Storage>(std::declval<Storage>()).template get_value<index>(Internal()))) {
  return std::forward<Visitor>(visitor)(
    std::forward<Storage>(storage).template get_value<index>(Internal()));
}

/// Trait which figures out what the return type of visitor caller is
template <unsigned index, typename Internal, typename Storage, typename Visitor>
struct visitor_caller_return_type {
  using type = decltype(
    visitor_caller<index, Internal, Storage>(std::forward<Storage>(std::declval<Storage>()),
                                             std::forward<Visitor>(std::declval<Visitor>())));
  static constexpr bool noexcept_value = noexcept(std::forward<Visitor>(std::declval<Visitor>())(
    std::forward<Storage>(std::declval<Storage>()).template get_value<index>(Internal())));
};

/// Helper which figures out the return type of multiple visitor calls
/// It's better for this to be separate of the dispatch mechanism, because
/// std::common_type can technically be order dependent. It's confusing if the
/// return type can change depending on the dispatch strategy used, and it
/// simplifies the dispatch code to only have to implement this once.
template <typename Internal, typename Storage, typename Visitor>
struct return_typer {
  template <unsigned index>
  struct helper {
    using type = typename visitor_caller_return_type<index, Internal, Storage, Visitor>::type;
  };

  template <unsigned index>
  struct noexcept_prop {
    static constexpr bool value = visitor_caller_return_type<index, Internal, Storage, Visitor>::noexcept_value;
  };
};

/// Same as the above, but we use a different strategy based on a binary tree,
/// and repeated testing of the "which" value.
///
/// The idea is that if there are multiple types, we just test if we are looking
/// in the first half or the second half, and branch to two different
/// instantiations of the binary_search_dispatch object as appropriate.
///
/// When arranged this way, the compiler can always inline the visitor calls,
/// and so for variants with few types this may be significantly faster.
///
/// The "which" value is not changed even as the type list gets smaller,
/// instead, the "base" value is increased.

template <typename return_t, typename Internal, unsigned int base, unsigned int num_types>
struct binary_search_dispatch {
  static_assert(num_types >= 2, "Something wrong with binary search dispatch");

  static constexpr unsigned int half = num_types / 2;

  template <typename Storage, typename Visitor>
  return_t operator()(const unsigned int which, Storage && storage, Visitor && visitor) {

    if (which < base + half) {
      return binary_search_dispatch<return_t, Internal, base, half>{}(
        which, std::forward<Storage>(storage), std::forward<Visitor>(visitor));
    } else {
      return binary_search_dispatch<return_t, Internal, base + half, num_types - half>{}(
        which, std::forward<Storage>(storage), std::forward<Visitor>(visitor));
    }
  }
};

template <typename return_t, typename Internal, unsigned int base>
struct binary_search_dispatch<return_t, Internal, base, 1u> {
  template <typename Storage, typename Visitor>
  return_t operator()(const unsigned int which, Storage && storage, Visitor && visitor) {
    // STRICT_VARIANT_ASSERT(which == base);

    return visitor_caller<base, Internal, Storage, Visitor>(std::forward<Storage>(storage),
                                                            std::forward<Visitor>(visitor));
  }
};

template <typename Internal, size_t num_types>
struct visitor_dispatch {

  template <typename Storage, typename Visitor>
  auto operator()(const unsigned int which, Storage && storage,
                  Visitor && visitor) noexcept(mpl::conjunction<
                                                 typename mpl::ulist_map<return_typer<Internal, Storage, Visitor>::template noexcept_prop,
                                                 mpl::count_t<num_types>>::type
                                               >::value) 
     -> typename mpl::typelist_fwd<mpl::common_return_type_t,
                 typename mpl::ulist_map<return_typer<Internal, Storage, Visitor>::template helper,
                                         mpl::count_t<num_types>>::type>::type {
    using return_t =
      typename mpl::typelist_fwd<mpl::common_return_type_t,
                                 typename mpl::ulist_map<return_typer<Internal, Storage,
                                                                      Visitor>::template helper,
                                                         mpl::count_t<num_types>>::type>::type;

    using chosen_dispatch_t = binary_search_dispatch<return_t, Internal, 0, num_types>;

    return chosen_dispatch_t{}(which, std::forward<Storage>(storage),
                               std::forward<Visitor>(visitor));
  }
};

} // end namespace detail

} // end namespace strict_variant

namespace strict_variant {
namespace detail {

// Implementation note:
// Internal visitors need to be able to access the "true" type, the
// reference_wrapper<T> when it is within the variant, to implement ctors
// and special memeber functions.
// External visitors are supposed to have this elided.
// The `get_value` function uses tag dispatch to do the right thing.

struct true_ {};
struct false_ {};

// Storage for the types in a list of types.
// Provides typed access using the index within the list as a template parameter.
// And some facilities for piercing recursive_wrapper

template <typename First, typename... Types>
struct storage {

  /***
   * Determine size and alignment of our storage
   */
  template <typename T>
  struct Sizeof {
    static constexpr size_t value = sizeof(T);
  };

  template <typename T>
  struct Alignof {
    static constexpr size_t value = alignof(T);
  };

  // size = max of size of each thing
  static constexpr size_t m_size = mpl::max<Sizeof, First, Types...>::value;

  // align = max align of each thing
  static constexpr size_t m_align = mpl::max<Alignof, First, Types...>::value;

  /***
   * Storage
   */

  // alignas(m_align) char m_storage[m_size];
  using aligned_storage_t = typename std::aligned_storage<m_size, m_align>::type;
  aligned_storage_t m_storage;

  void * address() { return reinterpret_cast<void *>(&m_storage); }
  const void * address() const { return reinterpret_cast<const void *>(&m_storage); }

  /***
   * Index -> Type
   */
  using my_types = mpl::TypeList<First, Types...>;

  template <size_t index>
  using value_t = mpl::Index_At<my_types, index>;

  /***
   * Typed access which pierces recursive_wrapper if detail::false_ is passed
   */
  template <size_t index, typename Internal>
  value_t<index> & get_value(const Internal &) & {
    return *reinterpret_cast<value_t<index> *>(this->address());
  }

  template <size_t index, typename Internal>
  const value_t<index> & get_value(const Internal &) const & {
    return *reinterpret_cast<const value_t<index> *>(this->address());
  }

  template <size_t index, typename Internal>
  value_t<index> && get_value(const Internal &) && {
    return std::move(*reinterpret_cast<value_t<index> *>(this->address()));
  }
};

} // end namespace detail
} // end namespace strict_variant

namespace strict_variant {

/***
 * Class variant
 */
template <typename First, typename... Types>
class variant {

  /***
   * Data members
   */

  using storage_t = detail::storage<First, Types...>;
  storage_t m_storage;

  int m_which;

  /***
   * Initialize and destroy
   */
  void destroy() noexcept {
    destroyer d;
    this->apply_visitor_internal(d);
  }

  template <size_t index, typename... Args>
  void initialize(Args &&... args) noexcept(
    noexcept(static_cast<storage_t *>(nullptr)->template initialize<index>(
      std::forward<Args>(std::declval<Args>())...))) {
    m_storage.template initialize<index>(std::forward<Args>(args)...);
    this->m_which = static_cast<int>(index);
  }

  /***
   * Used for internal visitors
   */
  template <typename Visitor>
  auto apply_visitor_internal(Visitor & visitor) -> typename Visitor::result_type {
    // Implementation note:
    // `detail::true_` here indicates that the visit is internal and we should
    // NOT pierce `recursive_wrapper`.
    return detail::visitor_dispatch<detail::true_, 1 + sizeof...(Types)>{}(m_which, m_storage,
                                                                           visitor);
  }

  struct destroyer;

public:
  template <typename ENABLE = void>
  variant() noexcept(std::is_nothrow_constructible<First>::value);

  ~variant() noexcept { this->destroy(); }

  /***
   * Accessors
   */

  int which() const noexcept { return m_which; }

  // Friend apply_visitor

  #define APPLY_VISITOR_UNEVALUATED_EXPR                                          \
    std::declval<Visitable>().get_visitor_dispatch()(                             \
      std::declval<Visitable>().which(),                                          \
      std::forward<Visitable>(std::declval<Visitable>()).storage(),               \
      std::forward<Visitor>(std::declval<Visitor>()))

  template <typename Visitor, typename Visitable>
  friend auto apply_visitor(Visitor &&, Visitable &&) noexcept(APPLY_VISITOR_UNEVALUATED_EXPR)
    -> decltype(APPLY_VISITOR_UNEVALUATED_EXPR);

  // Implementation details for apply_visitor
private:
  storage_t & storage() & { return m_storage; }
  storage_t && storage() && { return std::move(m_storage); }
  const storage_t & storage() const & { return m_storage; }

  detail::visitor_dispatch<detail::false_, 1 + sizeof...(Types)> get_visitor_dispatch() {
    return {};
  }
  detail::visitor_dispatch<detail::false_, 1 + sizeof...(Types)> get_visitor_dispatch() const {
    return {};
  }
};

/***
 * apply one visitor function. This is the basic version, used in implementation
 * of multivisitation.
 */
template <typename Visitor, typename Visitable>
auto
apply_visitor(Visitor && visitor, Visitable && visitable) noexcept(APPLY_VISITOR_UNEVALUATED_EXPR)
  -> decltype(APPLY_VISITOR_UNEVALUATED_EXPR) {
  return visitable.get_visitor_dispatch()(visitable.which(),
                                          std::forward<Visitable>(visitable).storage(),
                                          std::forward<Visitor>(visitor));
}

#undef APPLY_VISITOR_UNEVALUATED_EXPR

// destroyer
template <typename First, typename... Types>
struct variant<First, Types...>::destroyer {
  typedef void result_type;

  template <typename T>
  void operator()(T & t) const noexcept {
    t.~T();
  }
};

} // end namespace strict_variant

// Test noexcept annotations

namespace strict_variant {

struct some_visitor {
  double operator()(int i) const noexcept { return i; }
  double operator()(float f) const noexcept { return f; }
};

struct some_other_visitor {
  double operator()(int i) const noexcept { return i; }
  double operator()(float f) const noexcept(false) { return f; }
};

static_assert(noexcept(apply_visitor(some_visitor{}, std::declval<variant<int, float>>())), "Apply visitor noexcept annotation not working!");
static_assert(!noexcept(apply_visitor(some_other_visitor{}, std::declval<variant<int, float>>())), "Apply visitor noexcept annotation not working!");

} // end namespace strict_variant

int main() {}
