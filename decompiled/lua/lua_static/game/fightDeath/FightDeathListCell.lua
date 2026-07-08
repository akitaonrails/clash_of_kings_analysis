--[[ 
    领主死斗：战斗列表单元格
    2019.12.17   Awen
 ]]
local FightDeathListCell = class("FightDeathListCell", function() return cc.Layer:create() end)

function FightDeathListCell:create()
    local view = FightDeathListCell.new()
    Drequire("game.fightDeath.FightDeathListCell_ui"):create(view)
    return view
end

function FightDeathListCell:refreshCell(info, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.v_data = info

    if info then
        local _fightResult = atoi(info.Result)  -- 0：未开战    1：攻击方胜  2：防守方胜
        if _fightResult == 0 then
            self.ui.m_labelTime:setColor(cc.c3b(208, 124, 68))

            local function refresh()
                local _time = atoi(info.Time) - getTimeStamp()
                if _time >= 0 then
                    self.ui.m_labelTime:setString(getLang("9900217", format_time(_time)))  --9900217={0}后自动开战
                else
                    self.ui.m_labelTime:setString("")
                    self:cancelSchedule()
                end
            end
            refresh()
            self:cancelSchedule()
            self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) refresh() end, 1, false)
        else
            self.ui.m_labelTime:setColor(cc.c3b(147, 147, 147))
            self.ui.m_labelTime:setString(string.format("%s: %s", getLang("9900236"), CCCommonUtilsForLua:call("timeStampToDate", atoi(info.EndTime) / 1000)))  --9900236=结束于
        end
        
        self.ui.m_labelScope:setString(getLang("9900212", CC_ITOA_K(atoi(info.ArmyScope)))) --9900212=战斗规模：{0}
        for i = 1, 2 do
            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", self.v_data.Players[i].uid, self.v_data.Players[i].pic, self.v_data.Players[i].picfraId, self.v_data.Players[i].picVer, 95)
            self.ui["m_nodeHead" .. i]:removeAllChildren()
            self.ui["m_nodeHead" .. i]:addChild(headIcon)
            self.ui["m_labelPower" .. i]:setString(CC_CMDITOA(self.v_data.Players[i].power))
            self.ui["m_labelName" .. i]:setString(self.v_data.Players[i].userName)
            if _fightResult == 0 then
                self.ui["m_sprState" .. i]:setVisible(false)
            else
                local _sprFrame = nil
                if _fightResult == i then
                    _sprFrame = CCLoadSprite:call("getSF", "Icon_sidou_victory.png")
                else
                    _sprFrame = CCLoadSprite:call("getSF", "Icon_sidou_defeat.png")
                end
                self.ui["m_sprState" .. i]:setSpriteFrame(_sprFrame)
                self.ui["m_sprState" .. i]:setVisible(true)
            end
        end

        if info.Last then
            info.Last = nil
            CCSafeNotificationCenter:postNotification("FightDeathListView:refreshData")
        end
    end
end

function FightDeathListCell:cancelSchedule()
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
        self.schedule = nil
    end
end

function FightDeathListCell:onExit()
    self:cancelSchedule()
end

function FightDeathListCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self.touchx = x
        self.touchy = y
        self.touchMoved = false
        
        return true
    end
    return false
end

function FightDeathListCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function FightDeathListCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end

    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        if atoi(self.v_data.Result) == 0 then
            local view = Drequire("game.fightDeath.FightDeathReadyView").create(self.v_data)
            PopupViewController:addPopupView(view)
        end
    end
end

return FightDeathListCell