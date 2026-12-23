//
//  Identifiers.swift
//  WaypointExample
//
//  Created by Yousef Mohamed <youseef.elserwey@gmail.com>.
//  Copyright © 2026 Yousef Mohamed. MIT License.
//

// Accessibility identifiers shared by the app and its UI tests. Journey screens use
// `<flow>.<screen>`, and the Navigation Lab uses `lab.capability.<name>` for a capability
// and `lab.example.<name>` for a demo in it.
package nonisolated enum Identifiers {
    package static let splash = "splash"
    package static let signIn = "auth.signIn"
    package static let signInButton = "auth.signIn.submit"
    package static let signInEmail = "auth.signIn.email"
    package static let signInPassword = "auth.signIn.password"
    package static let signInCreateAccount = "auth.signIn.createAccount"
    package static let authCancel = "auth.cancel"
    package static let authError = "auth.error"
    package static let signInReason = "auth.signIn.reason"
    package static let signUpCode = "auth.signUp.code"
    package static let signUpNewCode = "auth.signUp.newCode"
    package static let signUpCodeSent = "auth.signUp.codeSent"
    package static let notice = "notice"
    package static let forgotPassword = "auth.signIn.forgotPassword"
    package static let filterButton = "shop.filter"
    package static let filterApply = "shop.filter.apply"
    package static let shopWishlist = "shop.wishlist"
    package static let resetSend = "auth.reset.send"
    package static let resetSent = "auth.reset.sent"
    package static let resetDone = "auth.reset.done"
    package static let signUpName = "auth.signUp.name"
    package static let signUpEmail = "auth.signUp.email"
    package static let signUpPassword = "auth.signUp.password"
    package static let signUpAcceptTerms = "auth.signUp.acceptTerms"
    package static let signUpTerms = "auth.signUp.terms"
    package static let signUpContinue = "auth.signUp.continue"
    package static let terms = "auth.terms"
    package static let termsDone = "auth.terms.done"
    package static let productSave = "product.save"
    package static let addToCart = "product.addToCart"
    package static let relatedProduct = "product.related"
    package static let navigationIssue = "navigation.issue"
    // Waypoint's own debug screen for a route with no destination in its stack names its title
    // this way.
    package static let missingDestinationTitle = "waypoint.missingDestination.title"
    package static let wishlist = "product.wishlist"
    package static let savedSheet = "product.saved"
    package static let viewWishlist = "product.saved.viewWishlist"
    package static let savedClose = "product.saved.close"
    package static let wishlistDone = "product.wishlist.done"
    package static let signedIn = "auth.signedIn"
    package static let signedInDone = "auth.signedIn.done"
    package static let productReviews = "product.reviews"
    package static let productShare = "product.share"
    package static let searchField = "search.field"
    package static let searchResultCount = "search.resultCount"
    package static let cartEmpty = "cart.empty"
    package static let browseShop = "cart.browseShop"
    package static let checkout = "cart.checkout"
    package static let checkoutAddress = "checkout.address"
    package static let closeCheckout = "checkout.close"
    package static let addAddress = "address.add"
    package static let addressSaved = "address.saved"
    package static let addressLabel = "address.form.label"
    package static let addressStreet = "address.form.street"
    package static let addressCity = "address.form.city"
    package static let addressPostcode = "address.form.postcode"
    package static let addressKeep = "address.form.keep"
    package static let saveAddress = "address.form.save"
    package static let continueToPayment = "checkout.continueToPayment"
    package static let continueToReview = "checkout.continueToReview"
    package static let reviewAddress = "checkout.review.address"
    package static let placeOrder = "checkout.placeOrder"
    package static let orderPlaced = "checkout.orderPlaced"
    package static let viewOrder = "checkout.viewOrder"
    package static let leaveCheckout = "checkout.leave"
    package static let removeFromCart = "cart.remove"
    package static let productRetry = "product.retry"
    package static let stockAlertSet = "product.stockAlertSet"
    package static let toast = "toast"
    package static let addressCancel = "address.form.cancel"
    package static let discardAddress = "address.form.discard"
    package static let editAddress = "address.edit"
    package static let deleteAddress = "address.delete"
    package static let confirmDeleteAddress = "address.delete.confirm"
    package static let continueShopping = "checkout.continueShopping"
    package static let ordersButton = "account.orders"
    package static let addressesButton = "account.addresses"
    package static let accountSignIn = "account.signIn"
    package static let accountName = "account.name"
    package static let accountWishlist = "account.wishlist"
    package static let orderTimeline = "order.timeline"
    package static let signOut = "account.signOut"
    package static let clearData = "settings.clearData"
    package static let confirmClearData = "settings.clearData.confirm"
    package static let duplicatePushRule = "settings.duplicatePushRule"
    package static let tryPushTwice = "settings.tryPushTwice"
    package static let queueLimit = "settings.queueLimit"
    package static let failureCount = "settings.failureCount"
    package static let tryMissingPop = "settings.tryMissingPop"
    package static let tryPresentTwice = "settings.tryPresentTwice"
    package static let tryUnrecovered = "settings.tryUnrecovered"
    package static let mainTabs = "main.tabs"
    package static let productList = "shop.products"
    package static let collectionScreen = "shop.collection"
    package static let goToCart = "shop.goToCart"
    package static let settingsButton = "account.settings"
    package static let labButton = "settings.lab"
    package static let lab = "lab"
    package static let labKind = "lab.kind"
    package static let labFinished = "lab.finished"
    package static let labFinishedLog = "lab.finished.eventLog"
    package static let tabsDemoPush = "lab.tabs.push"
    package static let tabsDemoPushed = "lab.tabs.pushed"
    package static let detailsOpen = "lab.details.open"
    package static let details = "lab.details"
    package static let detailsSize = "lab.details.size"
    package static let rootLogin = "lab.root.login"
    package static let rootLoginEmail = "lab.root.login.email"
    package static let rootLoginPassword = "lab.root.login.password"
    package static let rootLoginSubmit = "lab.root.login.submit"
    package static let rootLoginDemoAccount = "lab.root.login.demoAccount"
    package static let rootLoginError = "lab.root.login.error"
    package static let rootTabs = "lab.root.tabs"
    package static let rootSignOut = "lab.root.signOut"
    package static let rootExpire = "lab.root.expire"
    package static let whatsNewContinue = "lab.root.whatsNew.continue"
    package static let queuedOutcome = "lab.root.queuedOutcome"
    package static let linkField = "lab.link.field"
    package static let linkOpen = "lab.link.open"
    package static let linkRefused = "lab.link.refused"
    package static let linkNotification = "lab.link.notification"
    package static let linkBrokenNotification = "lab.link.brokenNotification"
    package static let linkPolicy = "lab.link.policy"
    package static let linkExport = "lab.link.export"
    package static let linkWaiting = "link.waiting"
    package static let sessionEnded = "orders.sessionEnded"
    package static let expireSession = "settings.expireSession"
    package static let labStylePicker = "lab.style.picker"
    package static let labStyleSample = "lab.style.sample"
    package static let labTryStyle = "lab.style.try"
    package static let labOpenLateDemo = "lab.late.open"
    package static let labLateOutcome = "lab.late.outcome"
    package static let labOpenReviews = "lab.noRouter.openReviews"
    package static let labMissingRouter = "lab.noRouter.issue"
    package static let labPreviewSample = "lab.preview.sample"
    package static let labDemoProduct = "lab.demo.product"
    package static let labDemoAddToCart = "lab.demo.addToCart"
    package static let labDemoReviews = "lab.demo.reviews"
    package static let labDemoReviewsScreen = "lab.demo.reviewsScreen"
    package static let labDemoCart = "lab.demo.cart"
    package static let labDemoClose = "lab.demo.close"
    package static let detailList = "lab.detail.list"
    package static let detailProduct = "lab.detail.product"
    package static let detailAddToCart = "lab.detail.addToCart"
    package static let detailBackToCart = "lab.detail.backToCart"
    package static let detailCart = "lab.detail.cart"
    package static let detailWriteReview = "lab.detail.writeReview"
    package static let detailReviewPosted = "lab.detail.reviewPosted"
    package static let detailReviewRating = "lab.detail.review.rating"
    package static let detailReviewNote = "lab.detail.review.note"
    package static let detailReviewPost = "lab.detail.review.post"
    package static let tabsDemo = "lab.tabs"
    package static let sheetDemoSize = "lab.sheet.size"
    package static let sheetDemoSwipe = "lab.sheet.swipe"
    package static let sheetDemoPresent = "lab.sheet.present"
    package static let sheetDemoCover = "lab.sheet.cover"
    package static let sheetDemoTree = "lab.sheet.tree"
    package static let sheetDemoPresentOnTop = "lab.sheet.presentOnTop"
    package static let sheetDemoDismiss = "lab.sheet.dismiss"
    package static let sheetDemoDismissFlow = "lab.sheet.dismissFlow"
    package static let sheetDemoDismissAll = "lab.sheet.dismissAll"
    package static let tabsDemoSelection = "lab.tabs.selection"
    package static let tabsDemoChange = "lab.tabs.change"
    package static let recoveredToast = "lab.toast.recovered"
    package static let eventLog = "lab.eventLog"
    package static let eventLogFilter = "lab.eventLog.filter"
    package static let navigationTree = "lab.tree"
    package static let productSizeGuide = "product.sizeGuide"
    package static let sizeGuide = "product.sizeGuide.sizes"
    package static let sizeGuideDone = "product.sizeGuide.done"
    package static let uiKitList = "lab.mixed.list"
    package static let uiKitListRow = "lab.mixed.list.row"
    package static let hostedProduct = "lab.mixed.product"
    package static let mixedSizeGuide = "lab.mixed.sizeGuide"
    package static let basket = "lab.mixed.basket"
    package static let basketCheckout = "lab.mixed.basket.checkout"
    package static let basketResult = "lab.mixed.basket.result"
    package static let hostedContinue = "lab.mixed.checkout.continue"
    package static let hostedPlace = "lab.mixed.checkout.place"
    package static let dialogAsk = "lab.dialog.ask"
    package static let dialogResult = "lab.dialog.result"
    package static let popoverOpen = "lab.popover.open"
    package static let popoverContent = "lab.popover.content"
    package static let copyTree = "lab.tree.copy"
    package static let currentTreeStep = "lab.tree.current"
    package static let restoreSnapshot = "lab.restore.snapshot"
    package static let restoreSheets = "lab.restore.sheets"
    package static let restoreInBackground = "lab.restore.background"
    package static let restoreSave = "lab.restore.save"
    package static let restoreRelaunch = "lab.restore.relaunch"
    package static let journeyPicker = "lab.journey.picker"
    package static let journeyScreen = "lab.journey.screen"
    package static let journeyFlow = "lab.journey.flow"
    package static let issuesCopy = "lab.issues.copy"
    package static let issueRow = "lab.issues.row"
    package static let launchChecks = "lab.issues.launch"
    package static let flowsCheck = "lab.flows.check"
    package static let flowsSample = "lab.flows.sample"
    package static let flowAlive = "lab.flows.alive"
    package static let flowReleased = "lab.flows.released"
    package static let strictMode = "lab.settings.strict"
    package static let revealValues = "lab.settings.reveal"
    package static let logLevel = "lab.settings.logLevel"
    package static let showTrail = "lab.settings.trail"

    package static func product(id: Int) -> String {
        "product.\(id)"
    }

    package static func sheetDemoLevel(_ level: Int) -> String {
        "lab.sheet.level.\(level)"
    }

    package static func detailReviewStars(_ rating: Int) -> String {
        "lab.detail.review.stars.\(rating)"
    }

    package static func wishlistSave(id: Int) -> String {
        "product.wishlist.save.\(id)"
    }

    package static func recentSearch(_ term: String) -> String {
        "search.recent.\(term)"
    }

    package static func collection(id: String) -> String {
        "collection.\(id)"
    }

    package static func address(label: String) -> String {
        "address.\(label)"
    }

    package static func order(id: Int) -> String {
        "order.\(id)"
    }

    package static func linkSample(_ sample: LinkSample) -> String {
        "lab.link.sample.\(sample.rawValue)"
    }

    package static func linkStep(_ number: Int) -> String {
        "lab.link.step.\(number)"
    }

    package static func labCapability(_ capability: LabCapability) -> String {
        "lab.capability.\(capability.rawValue)"
    }

    package static func labExample(_ example: LabExample) -> String {
        "lab.example.\(example.rawValue)"
    }

    package static func labStory(_ story: ViewModelStory) -> String {
        "lab.story.\(story.rawValue)"
    }

    package static func labTool(_ tool: LabTool) -> String {
        "lab.tool.\(tool.rawValue)"
    }

    package static func eventLogEntry(_ outcome: String) -> String {
        "lab.eventLog.\(outcome)"
    }
}
