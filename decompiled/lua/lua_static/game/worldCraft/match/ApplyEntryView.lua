local ApplyEntryView = class("ApplyEntryView", PopupBaseView)

function ApplyEntryView:create()
    return ApplyEntryView.new()
end

function ApplyEntryView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.roomData = self.ctrl:getDataByKey("rooms")

    Drequire("game.worldCraft.match.ApplyEntryView_ui"):create(self, 1)
    self:initView()
end

function ApplyEntryView:initView()
    local playerInfo = GlobalData:call("getPlayerInfo")
    local playerLevel = playerInfo:getProperty("level")
    local mainCityLv = GlobalDataCtr.getMainCityLevel()

    for index, room in ipairs(self.roomData) do
        local limitT = {} 
        
        if atoi(room.cityLimitLv) > 0 then
            if atoi(room.cityLimitLv) > 30 then
                local honorLv = atoi(room.cityLimitLv) - 30
                table.insert(limitT, getLang("45000329", honorLv))
            else
                table.insert(limitT, getLang("45000245", room.cityLimitLv))
            end
        end

        if atoi(room.userLimitLv) > 0 then
            table.insert(limitT, getLang("45000244", room.userLimitLv))
        end

        local limitStr = table.concat(limitT, "\n")
        self.ui["m_rText" .. index]:setString(limitStr)

        local canApply = true
        
        if mainCityLv > atoi(room.cityLimitLv) then
            canApply = false
        end

        if playerLevel < atoi(room.userLimitLv) then
            canApply = false
        end

        if canApply then
            self.ui["m_roomBtn" .. index]:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_roomBtn" .. index], getLang("45000246"))
        else
            self.ui["m_roomBtn" .. index]:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_roomBtn" .. index], getLang("45000247"))
        end
    end

    self:initOther()

    return true
end

function ApplyEntryView:initOther()
    --override me
end

function ApplyEntryView:onEnter()
    
end

function ApplyEntryView:onExit()

end

function ApplyEntryView:apply(room)
    self.ctrl:apply(room)
    self:call("closeSelf")
end

function ApplyEntryView:applyConfirm(room)
    local function callback() self:apply(room) end
    YesNoDialog:show(getLang("45000248"), callback)
end

function ApplyEntryView:onClickRoom1()
    self:applyConfirm(1)
end

function ApplyEntryView:onClickRoom2()
    self:applyConfirm(2)
end

function ApplyEntryView:onClickRoom3()
    self:applyConfirm(3)
end

function ApplyEntryView:onClickRwd()
    local view = Drequire("game.worldCraft.match.WorldCraftRewardView"):create()
    PopupViewController:addPopupInView(view)
end

function ApplyEntryView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

function ApplyEntryView:onClickRule()
    self.ctrl:showRule()
end

return ApplyEntryView