local AbstractSummary = Drequire("game.power.AbstractSummary")

local AllBiographySummary = class("AllBiographySummary", AbstractSummary)

function AllBiographySummary:ctor()
    self.super.ctor(self, "All_Biography")
    self.m_data = {}
end

function AllBiographySummary:parseData(tbl)
    
end

function AllBiographySummary:getData()
    local ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    local array = {}
    local data = ctl.bookDataList or {}
    for key, value in pairs(data) do
        local bookData = value
        for index, value2 in ipairs(bookData.cards) do
            local cardData = value2
            if cardData.config then
                table.insert(array, {
                    id = cardData.config.id,
                })
            end
        end
    end
    return array
end

function AllBiographySummary:getDatByBookType(type)
    local ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    local array = {}
    local data = ctl.bookDataList or {}
    for key, value in pairs(data) do
        local bookData = value
        if value.type == type then
            for index, value2 in ipairs(value.cards) do
                local cardData = value2
                if cardData.config then
                    table.insert(array, {
                        id = cardData.config.id,
                    })
                end
            end
            break
        end
    end
    return array
end

function AllBiographySummary:getDatByBookTypeAndCardIndex(type, index)
    local ctl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
    local array = {}
    local data = ctl.bookDataList or {}
    for key, value in pairs(data) do
        local bookData = value
        if value.type == type then
            for index, value2 in ipairs(value.cards) do
                local cardData = value2
                if cardData.index == index and cardData.config then
                    table.insert(array, {
                        id = cardData.config.id,
                    })
                    break
                end
            end
            break
        end
    end
    return array
end

function AllBiographySummary:summary(data)
    if not data then
        data = self:getData()
    end
    return self:_summary(data)
end

function AllBiographySummary:summaryBook(type)
    local data = self:getDatByBookType(type)
    return self:summary(data)
end

function AllBiographySummary:summaryCard(type, index)
    local data = self:getDatByBookTypeAndCardIndex(type, index)
    return self:summary(data)
end

return AllBiographySummary