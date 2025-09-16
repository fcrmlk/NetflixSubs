//
//  ContentView.swift
//  Netflix Subs
//
//  Created by HaiDeR AwAn on 16/09/2025.
//

import SwiftUI

// MARK: - Models & Sheet Enum

struct Items: Identifiable, Hashable {
    let id = UUID()
    var image: Image
    var title: String

    static func == (lhs: Items, rhs: Items) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum ActiveSheet: Identifiable {
    case appPicker, amountEditor, categoryPicker, datePicker, frequencyPicker
    var id: Int { hashValue }
}

// MARK: - Main View

struct SubscriptionEditorView: View {
    
    @State private var isOn: Bool = true
    @State private var appNameValue: Items = Items(image: Image(.netflix), title: "Netflix")
    @State private var amountValue: String = "50.00"
    @State private var categoryValue: String = "Loan"
    @State private var frequencyValue: String = "Weekly"
    @State private var remindMeValue: String = "2 days before"
    @State private var startDate = Date()
    @State private var selectedCategoryIcon: Image = Image(.loan)

    // Single sheet state
    @State private var activeSheet: ActiveSheet?

    var body: some View {
        ZStack {
            Color(hex: "#F8F8F8")
                .ignoresSafeArea()

            VStack(spacing: 20) {
                HeaderView()

                // Top card with app icon/title
                ZStack {
                    CustomRectView()
                    HStack {
                        appNameValue.image
                            .resizable()
                            .frame(width: 50, height: 50)
                            .padding()
                        VStack(alignment: .leading, spacing: 5) {
                            Text(appNameValue.title)
                                .graphik(size: 18, style: .medium, color: .customValueColor)
                            Text("$\(amountValue)")
                                .graphik(size: 16, style: .regular, color: .customValueGrayColor)
                        }
                        .padding(.leading, -6)
                        Spacer()
                    }
                }

                // Details card (app, amount, category)
                ZStack {
                    CustomRectView(height: 174)
                    VStack(spacing: 6) {
                        CustomValuesView(titleName: "App", isShowArrow: true, isImageShow: false, value: $appNameValue.title) {
                            activeSheet = .appPicker
                        }

                        CustomValuesView(titleName: "Amount", isShowArrow: false, value: $amountValue) {
                            activeSheet = .amountEditor
                        }

                        CustomValuesView(titleName: "Category", isImageShow: true, isLast: true, value: $categoryValue) {
                            activeSheet = .categoryPicker
                        }
                    }
                }

                // More details card (date, reminders, frequency, toggle)
                ZStack {
                    CustomRectView(height: 232)
                    VStack(spacing: 4) {
                        HStack {
                            Text("Start Date")
                                .graphik(size: 16, style: .regular, color: .customValueGrayColor)
                            Spacer()
                            Text(startDate.formatted(.dateTime
                                .month(.abbreviated)
                                .day(.twoDigits)
                                .year(.defaultDigits)))
                                .graphik(size: 16, style: .regular, color: Color(hex: "1C1E22"))
                        }
                        .padding(18)
                        .onTapGesture {
                            activeSheet = .datePicker
                        }

                        CustomDividerView()

                        CustomValuesView(titleName: "Remind Me", isShowArrow: true, value: $remindMeValue) {
                            // No values for now
                        }

                        CustomValuesView(titleName: "Frequency", isShowArrow: true, value: $frequencyValue) {
                            activeSheet = .frequencyPicker
                        }

                        Toggle(isOn: $isOn) {
                            Text("Active")
                                .graphik(size: 16, style: .regular, color: .customValueGrayColor)
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 6)
                    }
                }

                Spacer()
            }
            .padding(.top, 14)
            .padding(.horizontal, 16)
            
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .appPicker:
                    SelectionListView(
                        isSearchBarHidden: false,
                        title: "App",
                        items: [
                            Items(image: Image(.netflixIcon), title: "Netflix"),
                            Items(image: Image(.shopify), title: "Spotify"),
                            Items(image: Image(.nytimes), title: "New York Times"),
                            Items(image: Image(.wallstreet), title: "Wall Street Journal"),
                            Items(image: Image(.hulu), title: "Hulu"),
                            Items(image: Image(.apple), title: "Apple"),
                            Items(image: Image(.amazon), title: "Amazon")
                        ],
                        selectedTitle: appNameValue.title
                    ) { choice in
                        appNameValue = choice
                        activeSheet = nil
                    }
                    .presentationDetents([.fraction(0.70)])

                case .amountEditor:
                    AmountEditorView(amount: $amountValue) {
                        activeSheet = nil
                    }
                    .presentationDetents([.fraction(0.50)])

                case .categoryPicker:
                    SelectionListView(
                        isSearchBarHidden: true,
                        title: "Category",
                        items: [
                            Items(image: Image(.subscription), title: "Subscription"),
                            Items(image: Image(.utility), title: "Utility"),
                            Items(image: Image(.card), title: "Card Payment"),
                            Items(image: Image(.loan), title: "Loan"),
                            Items(image: Image(.rent), title: "Rent")
                        ],
                        selectedTitle: categoryValue
                    ) { choice in
                        categoryValue = choice.title
                        selectedCategoryIcon = choice.image
                        activeSheet = nil
                    }
                    .presentationDetents([.height(373), .medium])

                case .datePicker:
                    DatePickerSheet(date: $startDate) {
                        activeSheet = nil
                    }
                    .presentationDetents([.fraction(0.40)])

                case .frequencyPicker:
                    SelectionListView(
                        isSearchBarHidden: true,
                        title: "Frequency",
                        items: [
                            Items(image: Image(""), title: "Weekly"),
                            Items(image: Image(""), title: "Monthly"),
                            Items(image: Image(""), title: "Anually")
                        ],
                        selectedTitle: frequencyValue
                    ) { choice in
                        frequencyValue = choice.title
                        activeSheet = nil
                    }
                    .presentationDetents([.fraction(0.35)])
                }
            }
        }
    }
}

// MARK: - Amount Editor (sheet)

struct AmountEditorView: View {
    @Binding var amount: String
    var onDone: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            // Sheet header
            HStack {
                Text("Hide").opacity(.zero)
                Spacer()
                Text("Edit Amount")
                    .graphik(size: 18, style: .medium, color: .customValueColor)
                Spacer()
                Button {
                    dismiss()
                    onDone()
                } label: {
                    Text("Done")
                        .foregroundColor(Color(hex: "#002FFF"))
                        .bold()
                }
            }
            .padding()

            // Amount input
            HStack {
                Image(.dollarSign)
                TextField("$0.00", text: $amount)
                    .textFieldStyle(PlainTextFieldStyle())
                    .keyboardType(.decimalPad)
                    .font(.custom("GraphikTrial-Regular", size: 16))
                    .foregroundColor(Color(hex: "#1C1E22"))
                    .frame(height: 50)
            }
            .padding(10)
            .background(.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(hex: "#D0D5DD"), lineWidth: 1)
            )
            .padding(.horizontal)

            Spacer()
        }
    }
}

// MARK: - DatePicker Sheet

struct DatePickerSheet: View {
    @Binding var date: Date
    var onDone: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            HStack {
                Text("Hide").opacity(.zero)
                Spacer()
                Text("Start Date")
                    .graphik(size: 18, style: .medium, color: .customValueColor)
                Spacer()
                Button {
                    dismiss()
                    onDone()
                } label: {
                    Text("Done")
                        .foregroundColor(Color(hex: "#002FFF"))
                        .bold()
                }
            }
            .padding()

            DatePicker("Start Date", selection: $date, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()

            Spacer()
        }
    }
}

// MARK: - SelectionListView (search + checkmark + uses Items)

struct SelectionListView: View {
    var isSearchBarHidden: Bool = false
    var title: String
    var items: [Items]
    var selectedTitle: String? = nil
    var onSelect: (Items) -> Void

    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss

    var filteredItems: [Items] {
        if searchText.isEmpty { return items }
        return items.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        VStack(spacing: 20) {
            // Sheet header
            HStack {
                Text("Hide").opacity(.zero)
                Spacer()
                Text(title)
                    .graphik(size: 18, style: .medium, color: .customValueColor)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .foregroundColor(Color(hex: "#002FFF"))
                        .bold()
                }
            }
            .padding(.horizontal)

            // Search bar (if not hidden)
            if !isSearchBarHidden {
                HStack {
                    Image(.search)
                    TextField("Search", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.custom("GraphikTrial-Regular", size: 16))
                        .foregroundColor(Color(hex: "#1C1E22"))
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(hex: "#D0D5DD"), lineWidth: 1)
                )
                .padding(.horizontal)
            }

            // List of items
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(filteredItems) { item in
                        Button {
                            onSelect(item)
                        } label: {
                            HStack(spacing: 12) {
                                item.image
                                    .resizable()
                                    .frame(width: 30, height: 30)
                                Text(item.title)
                                    .graphik(size: 16, style: .regular, color: .customValueColor)
                                Spacer()
                                if let selected = selectedTitle, selected == item.title {
                                    Image("check_circle")
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                        }

                        CustomDividerView()
                            .padding(.horizontal, -20)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Reusable UI Pieces (kept & refined)

struct CustomRectView: View {
    var height: CGFloat = 90
    var color: Color = .white

    var body: some View {
        Rectangle()
            .frame(height: height)
            .foregroundColor(color)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct CustomDividerView: View {
    var body: some View {
        Rectangle()
            .frame(height: 1)
            .padding(.horizontal)
            .foregroundStyle(Color(hex: "#E6E8EB"))
    }
}

struct CustomValuesView: View {
    var height: CGFloat = 90
    var titleName: String = "App"
    var isShowArrow: Bool = true
    var isImageShow: Bool = false
    var isLast: Bool = false

    @Binding var value: String
    var onButtonTap: () -> Void

    var body: some View {
        VStack(spacing: .zero) {
            HStack {
                Text(titleName)
                    .graphik(size: 16, style: .regular, color: .customValueGrayColor)
                Spacer()
                HStack(spacing: 8) {
                    if isImageShow {
                        Image(systemName: "dollarsign.circle")
                    }
                    Text(value)
                        .graphik(size: 16, style: .regular, color: .customValueColor)
                    if isShowArrow {
                        Image(.unfoldMore)
                    }
                }
                .onTapGesture {
                    onButtonTap()
                }
            }
            .padding(18)

            if !isLast {
                CustomDividerView()
            }
        }
    }
}

struct HeaderView: View {
    var body: some View {
        HStack {
            Button {
                print("Back button pressed")
            } label: {
                Image(.backButton)
            }
            Spacer()
            Text("Edit Subscription")
                .graphik(size: 18, style: .medium, color: .customValueColor)
            Spacer()
            Button {
                print("Save pressed")
            } label: {
                Text("Save")
                    .foregroundColor(Color(hex: "#002FFF"))
                    .foregroundStyle(.primary).bold()
            }
        }
    }
}

// MARK: - Preview

#Preview(body: {
    SubscriptionEditorView()
})
