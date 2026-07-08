local MainBtnsConfig = class("MainBtnsConfig", Drequire("game.NightCity.building.NCBtnsConfigBase"))

function MainBtnsConfig:addFunBtn()
    if require("game.NightCity.control.NCTaskController").getInstance():isOpen() then
        -- 永夜任务
        local param = {
            icon = "dailyActive_icon.png",
            text = "52226922",
            callback = function ()
                local view = Drequire("game.NightCity.mainCity.NCTaskView").new()
                PopupViewController:addPopupView(view)

                self:hideBtnsView()
            end
        }
        table.insert(self.m_dataList, param)
    end

    -- 圣器
    if RelicController:getInstance():isOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "relic_face")
        local param = {
            icon = "relic_rukou_icon.png",
            text = "52376378",    --52376378=珍宝
            callback = function ()
                RelicController:getInstance():openRelicView()
                self:hideBtnsView()
            end
        }
        table.insert(self.m_dataList, param)
    end

    -- 说明
    local param = {
        icon = "night_city_introduce.png",
        text = "52226923",    --52226923 帮助
        callback = function ()
            CCLoadSprite:call("loadDynamicResourceByName", "TreasureMap_face")
            CCLoadSprite:call("loadDynamicResourceByName", "NCIntroduce_face")
            local Introduce =  Drequire("game.FestivalActivities.TreasureMap.TreasureMapActIntroduce")
            local view = Introduce:create( "nightCity_guide")
            PopupViewController:addPopupView(view)
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)
end

return MainBtnsConfig