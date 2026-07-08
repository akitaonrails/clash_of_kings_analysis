
local OverviewTypeDefine = require("game.CommonPopup.OverviewNew.OverviewTypeDefine")

local OverviewSubCell = class("OverviewSubCell", function()
    return cc.TableViewCell:create()
end)

local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()



function OverviewSubCell:create()
    local cell = OverviewSubCell.new()
    Drequire("game.CommonPopup.OverviewNew.OverviewSubCell_ui"):create(cell)
    return cell
end

function OverviewSubCell:onEnter()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
end

function OverviewSubCell:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
    if self.m_richDes then
        self.m_richDes:removeFromParent()
        self.m_richDes = nil
    end

    if self.m_timeDes then
        self.m_timeDes:removeFromParent()
        self.m_timeDes = nil
    end
end

function OverviewSubCell:setData(subData)
    self.data = subData
    local spIcon = CCLoadSprite:call("getSF", subData.icon..".png")
    if spIcon then
        self.ui.m_iconSpr:setSpriteFrame(spIcon)
        local iconScale = subData.icon_scale
        if iconScale ~= nil then
            iconScale = tonumber(iconScale)
            self.ui.m_iconSpr:setScale(iconScale)
        end
    end

    self.ui.m_btn:setVisible(true)
    self.ui.m_progressNode:setVisible(false)
    self.ui.m_redPoint:setVisible(false)

    local stateInfo = OverviewController:getStateInfo(self.data)
    if not stateInfo then
        return
    end
    
    self.m_stateInfo = stateInfo
    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btn, "Common666_butten_lv_xiao2.png")
    if stateInfo.state == OverviewTypeDefine.State.Lock or stateInfo.state == OverviewTypeDefine.State.Init then
        CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btn, "Common666_butten_zhihui_zhong.png")
        self.ui.m_jumpSpr:setVisible(false)
        self.ui.m_lockSpr:setVisible(true)
        self.ui.m_duihaoSpr:setVisible(false)
    elseif stateInfo.state == OverviewTypeDefine.State.Complete then
        self.ui.m_jumpSpr:setVisible(false)
        self.ui.m_lockSpr:setVisible(false)
        self.ui.m_duihaoSpr:setVisible(true)
    else 
        self.ui.m_lockSpr:setVisible(false)
        self.ui.m_jumpSpr:setVisible(true)
        self.ui.m_duihaoSpr:setVisible(false)
    end

    if stateInfo.showRed ~= nil and stateInfo.showRed == true then
        self.ui.m_redPoint:setVisible(true)
    end

    if stateInfo.cancelDuihao ~= nil and stateInfo.cancelDuihao == true then
        self.ui.m_duihaoSpr:setVisible(false)
    end

    if stateInfo.cancelJump ~= nil and stateInfo.cancelJump == true then
        self.ui.m_jumpSpr:setVisible(false)
        self.ui.m_btn:setVisible(false)
        self.ui.m_redPoint:setVisible(false)
    end

    if self.m_richDes then
        self.m_richDes:removeFromParent()
        self.m_richDes = nil
    end

    local descInfo = OverviewController:getStateDescInfo(self.data, stateInfo)
    self.m_descInfo = descInfo
    if not string.isNilOrEmpty(descInfo[1]) then
        self.ui.m_desLabel:setString(descInfo[1])
    end

    if not string.isNilOrEmpty(descInfo[2]) then
        self.m_richDes = IFHyperlinkText:call("create", descInfo[2], cc.size(260,0), true, false)
        if self.m_richDes then
            self.m_richDes:setAnchorPoint(ccp(0.5,0.5))
            self.m_richDes:setPosition(self.ui.m_desLabel2:getPosition())
            self.ui.m_desLabel2:getParent():addChild(self.m_richDes)
            self.ui.m_desLabel2:setString("")
        end
    end

    if not string.isNilOrEmpty(stateInfo.icon) then
        self.ui.m_iconSpr:setSpriteFrame(CCLoadSprite:call("loadResource", stateInfo.icon))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSpr, 52, true)
    end

    self:updateTime(0)
end

function OverviewSubCell:refreshData()
    -- 行军队列刷新需要重置uuid 否则获取不到
    if not string.isNilOrEmpty(self.m_stateInfo.marchUuid) then
        OverviewController:removeFromTroopList(self.m_stateInfo.marchUuid)
    end

    self:setData(self.data)
end

function OverviewSubCell:checkShowProgress()
    local curWorldTime = getWorldTime()
    if not self.m_stateInfo then
        return
    end
    
    if self.m_stateInfo.finishTime ~= nil and self.m_stateInfo.totalTime ~= nil and self.m_stateInfo.state == OverviewTypeDefine.State.Doing then
        local leftTime = self.m_stateInfo.finishTime - curWorldTime
        if leftTime >= 0 then
            self.ui.m_progressNode:setVisible(true)
            local scale = 1 - leftTime / self.m_stateInfo.totalTime
            if scale < 0 then scale = 0 end
            if scale > 1 then scale = 1 end
            self.ui.m_proSpr:setScaleX(scale)
            self.ui.m_desLabel2:setString(CC_SECTOA(leftTime))
            self.ui.m_desLabel2:enableOutline(cc.c4b(0, 0, 0, 255), 1)

            if self.m_richDes then
                self.m_richDes:removeFromParent()
                self.m_richDes = nil
            end
        elseif leftTime < 0 and leftTime >= -1 then
            self.ui.m_progressNode:setVisible(false)
            self:refreshData()
        else
            self.ui.m_progressNode:setVisible(false)
            if self.entry then
                self:getScheduler():unscheduleScriptEntry(self.entry)
                self.entry = nil
            end
        end
    elseif self.m_stateInfo.curValue ~= nil and self.m_stateInfo.maxValue ~= nil then
        self.ui.m_progressNode:setVisible(true)
        local scale = self.m_stateInfo.curValue / self.m_stateInfo.maxValue
        if scale < 0 then scale = 0 end
        if scale > 1 then scale = 1 end
        self.ui.m_proSpr:setScaleX(scale)
        self.ui.m_desLabel2:setString(tostring(self.m_stateInfo.curValue).."/"..tostring(self.m_stateInfo.maxValue))
        self.ui.m_desLabel2:enableOutline(cc.c4b(0, 0, 0, 255), 1)
        if self.m_stateInfo.curValue >= self.m_stateInfo.maxValue and self.m_stateInfo.curValue > 0 then
            self.ui.m_redPoint:setVisible(true)
        end
        if self.m_richDes then
            self.m_richDes:removeFromParent()
            self.m_richDes = nil
        end

        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    else 
        self.ui.m_progressNode:setVisible(false)
        if self.entry and self.m_stateInfo.endTime == nil then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
    end
end

function OverviewSubCell:refreshDesTime()
    if string.isNilOrEmpty(self.m_stateInfo.endTime) then
        return
    end

    if string.isNilOrEmpty(self.m_descInfo[2]) then
        return
    end

    local leftTime = self.m_stateInfo.endTime - getWorldTime()

    if leftTime >= 0 then
        if not self.m_timeDes then
            self.m_timeDes = cc.Label:create()
            self.m_timeDes:setSystemFontSize(18)
            self.m_timeDes:setDimensions(280, 0)
            self.m_timeDes:setPosition(self.ui.m_desLabel2:getPosition())
            self.m_timeDes:setAnchorPoint(self.ui.m_desLabel2:getAnchorPoint())
            self.m_timeDes:setColor(cc.c3b(246, 232, 154))
            self.m_timeDes:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
            self.ui.m_desLabel2:getParent():addChild(self.m_timeDes)
        end
        self.m_timeDes:setString(getLang("52666162", CC_SECTOA(leftTime))) -- 空闲中(剩余时间{0})

        if self.m_richDes then
            self.m_richDes:removeFromParent()
            self.m_richDes = nil
        end
    elseif leftTime < 0 and leftTime >= -1 then
        if self.m_timeDes then
            self.m_timeDes:removeFromParent()
            self.m_timeDes = nil
        end
        self:refreshData()
    else 
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end

    end
end

function OverviewSubCell:updateTime(dt)
    self:checkShowProgress()
    self:refreshDesTime()
end

function OverviewSubCell:onClickBtn()
    CCSafeNotificationCenter:postNotification("overview.goto")

    OverviewController:onGoto(self.data, self.m_stateInfo)

    local params = {
        type = self.data.type,
        subType = self.data.subType
    }
    LogController:sendBiEvent("OverviewNew_tab", params)
end

return OverviewSubCell