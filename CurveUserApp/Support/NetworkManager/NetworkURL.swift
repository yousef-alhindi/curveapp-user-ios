import Foundation
let kIsAppInstalled             = "isAppInstalled"
enum BaseURL {
    static let development  = "http://157.241.64.194:5000/api/v1"
    static let release      = "http://157.241.64.194:5000/api/v1"
    
    static func value() -> String {
        switch BuildConfiguration.shared.environment {
        case .debug:
            return BaseURL.development
        case .release:
            return BaseURL.release
        }
    }
}

enum NetworkEndPoint: String {
    case auth                           = "/user/auth/users"
    case otp                            = "/user/auth/users/otp"
    case completeProfile                = "/user/auth/profileComplete"
    case uploadImage                    = "/user/auth/uploadFile"
    case banner                         = "/user/dashboard/banner"
    case deliveryTakeaway               = "/user/dashboard/restaurantListByDeliveryType"
    case nearByRestro                   = "/user/dashboard/nearByRestaurant"
    case allRestrorant                  = "/user/dashboard/all"
    case allRestro                      = "/user/restaurant/getAllRestaurants"
    case featuredRestro                 = "/user/dashboard/featureList"
    case addToCart                      = "/user/carts"
    case addToWithCustomizationCart     = "/user/carts/customize"
    case deleteAccount                  = "/user/auth/deleteUser"
    
    case updateProfile                  = "/user/auth/updateUser"
    case logout                         = "/user/auth/logout"
    case allCategoryRestaurant          = "/user/restaurant/getHomePageRestaurant"
    case cuisine                        = "/user/restaurants/getRes-cuisine-category"
    case getWishlist                    = "/user/wishlists"
    case addAddress                     = "/user/address/"
    case updateAddress                  = "/user/address/updateAddress"
    case deleteAddress                  = "/user/address/deleteAddress"
    case createOrder                    = "/user/order"
    case getDeliveryFare                = "/user/carts/getDeliveryFare"
    case getDiscountAmount              = "/user/carts/getDiscountAmount"
    case rating                         = "/user/restaurants/restaurantRating"
    case updateCustomItem               = "/user/carts/customizeCartItems"
    case addCartRestroPackage           = "/user/carts/foodPackage"
    case getServiceBannerList           = "/user/restaurants/adminPackage/getServiceBannerList"
    case addCartAdminPackage            = "/user/carts/adminPackage"
    case getDeliveryFareRestroPackage   = "/user/carts/getFoodPackageDeliveryFare"
    case createRestroPackageOrder       = "/user/order/packageOrder"
    case getDeliveryFareAdminPackage    = "/user/carts/getAdminPackageDeliveryFare"
    case createAdminPackageOrder        = "/user/order/adminPackageOrder"
    case rateFoodPackage                = "/user/order/rateOrder"
    case renewFoodPackage               = "/user/order/renewOrder"
    case playPausePackage               = "/user/order/playPausePackage"
    case substituteItem                 = "/user/order/selectSubstituteItem"
    case migratePackage                 = "/user/order/migratePackage"
    case addToCartSupplementProduct     = "/user/supplement/addToCart"
    case mutiCartList                   = "/user/supplement/multiCartList"
    case getSupplementDeliveryFare      = "/user/supplement/getDeliveryFare"
    case getSupplementDiscountAmount    = "/user/supplement/getDiscountAmount"
    case createSupplementOrder          = "/user/supplement/createOrder"
    case ratingSupplement               = "/user/supplement/rateOrder"
    case gymfav                         = "/user/gym/listWishlistedGyms"
    case addToCartGymPackage            = "/user/gym/addToCart"
    case getCartGymPackage              = "/user/gym/getCartData"
    case applyGymPromocode              = "/user/gym/applyPromoCode"
    case checkoutGymPackageOrder        = "/user/gym/checkout"
    case rateGymPackage                 = "/user/gym/rateGym"
    case getSubscriptions               = "/user/gym/getSubscriptions"
    case getFaq             = "/user/cms/faqList?service=5"
    case support                        = "/user/support"
    
    func withBaseURL() -> String {
        return "\(BaseURL.value())\(self.rawValue)"
    }
}

enum NetworkURL {
    case endpoint(NetworkEndPoint)
    case custom(String)
}
