//
//  CalendarWidget.swift
//  CalendarWidget
//
//  iOS WidgetKit Extension for Calendar Widget
//  Note: This file needs to be added to a WidgetKit Extension target in Xcode
//

import WidgetKit
import SwiftUI

struct CalendarWidgetEntry: TimelineEntry {
    let date: Date
    let monthName: String
    let year: Int
    let day: Int
    let weekday: String
    let weekDates: [Int]
}

struct CalendarWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> CalendarWidgetEntry {
        let now = Date()
        let calendar = Calendar.current
        return CalendarWidgetEntry(
            date: now,
            monthName: calendar.monthSymbols[calendar.component(.month, from: now) - 1],
            year: calendar.component(.year, from: now),
            day: calendar.component(.day, from: now),
            weekday: calendar.weekdaySymbols[calendar.component(.weekday, from: now) - 1],
            weekDates: getCurrentWeekDates()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (CalendarWidgetEntry) -> ()) {
        let entry = placeholder(in: context)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CalendarWidgetEntry>) -> ()) {
        let now = Date()
        let calendar = Calendar.current
        
        // Read data from UserDefaults shared container
        let sharedDefaults = UserDefaults(suiteName: "group.com.example.zego_cloud_demo")
        let monthName = sharedDefaults?.string(forKey: "month_name") ?? calendar.monthSymbols[calendar.component(.month, from: now) - 1]
        let year = sharedDefaults?.integer(forKey: "year") != 0 ? sharedDefaults?.integer(forKey: "year") ?? calendar.component(.year, from: now) : calendar.component(.year, from: now)
        let day = sharedDefaults?.integer(forKey: "day") != 0 ? sharedDefaults?.integer(forKey: "day") ?? calendar.component(.day, from: now) : calendar.component(.day, from: now)
        let weekday = sharedDefaults?.string(forKey: "weekday") ?? calendar.weekdaySymbols[calendar.component(.weekday, from: now) - 1]
        
        let weekDatesString = sharedDefaults?.string(forKey: "week_dates") ?? ""
        let weekDates = weekDatesString.isEmpty ? getCurrentWeekDates() : weekDatesString.split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        
        let entry = CalendarWidgetEntry(
            date: now,
            monthName: monthName,
            year: year,
            day: day,
            weekday: weekday,
            weekDates: weekDates
        )
        
        // Update every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: now)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func getCurrentWeekDates() -> [Int] {
        let calendar = Calendar.current
        let now = Date()
        var dates: [Int] = []
        
        // Get Monday of current week
        let dayOfWeek = calendar.component(.weekday, from: now)
        let daysFromMonday = dayOfWeek == 1 ? 6 : dayOfWeek - 2 // Sunday = 1, Monday = 2
        guard let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: now) else {
            return []
        }
        
        // Get 7 days starting from Monday
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: monday) {
                dates.append(calendar.component(.day, from: date))
            }
        }
        
        return dates
    }
}

struct CalendarWidgetView: View {
    var entry: CalendarWidgetEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.monthName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    Text("\(entry.year)")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 50, height: 50)
                    Text("\(entry.day)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            // Weekday
            Text(entry.weekday)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            // Week view
            HStack(spacing: 0) {
                ForEach(0..<7) { index in
                    VStack(spacing: 4) {
                        Text(["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][index])
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                        if index < entry.weekDates.count {
                            Text("\(entry.weekDates[index])")
                                .font(.system(size: 12, weight: isToday(index) ? .bold : .regular))
                                .foregroundColor(isToday(index) ? .blue : .primary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
    }
    
    private func isToday(_ index: Int) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        let dayOfWeek = calendar.component(.weekday, from: now)
        let currentIndex = dayOfWeek == 1 ? 6 : dayOfWeek - 2 // Sunday = 1, Monday = 2
        return index == currentIndex
    }
}

@main
struct CalendarWidget: Widget {
    let kind: String = "CalendarWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CalendarWidgetProvider()) { entry in
            CalendarWidgetView(entry: entry)
        }
        .configurationDisplayName("Calendar Widget")
        .description("Display current date and calendar information.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct CalendarWidget_Previews: PreviewProvider {
    static var previews: some View {
        CalendarWidgetView(entry: CalendarWidgetEntry(
            date: Date(),
            monthName: "January",
            year: 2024,
            day: 15,
            weekday: "Monday",
            weekDates: [8, 9, 10, 11, 12, 13, 14]
        ))
        .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}

