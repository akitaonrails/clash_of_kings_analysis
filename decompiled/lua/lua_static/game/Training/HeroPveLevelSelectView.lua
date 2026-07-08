---
--- Created by pengzhou.
--- DateTime: 2018/5/9 上午11:44
---

local HeroPveLevelSelectView = class("HeroPveLevelSelectView",
function()
    return PopupBaseView:create()
end)

function HeroPveLevelSelectView:create()
    local view = HeroPveLevelSelectView.new()
    Drequire("game.Training.HeroPveLevelSelectView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function HeroPveLevelSelectView:initView()


    self.ui.m_titleLabel:setString(getLang("4502050")) -- 4502050=难度选择

    self.ui.m_Label1:setString(getLang("4502044")) -- 4502044=简单试炼
    self.ui.m_Label2:setString(getLang("4502045")) -- 4502045=普通试炼
    self.ui.m_Label3:setString(getLang("4502046")) -- 4502046=困难试炼
    self.ui.m_Label4:setString(getLang("4502047")) -- 4502047=炼狱试炼


    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button1, getLang("137531")) -- 137531=挑战
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button2, getLang("137531"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button3, getLang("137531"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_Button4, getLang("137531"))

    local PveDataController = require("game.Training.PveDataController")
    local maxGroupId =  tonumber(PveDataController:getInstance().maxGroupId)
    local maxPassedGroupId =  tonumber(PveDataController:getInstance().maxPassedGroupId)
    local groupId = tonumber(PveDataController:getInstance().groupId)
    self.passedMaxGroup = PveDataController:getInstance().passedMaxGroup
    -- local maxGroupId = 4
    for i = 1, 4 do
        if i <= maxGroupId then
            self.ui["m_Button" .. i]:setEnabled(true)
            self.ui["m_lockSprite" .. i]:setVisible(false)
        else
            self.ui["m_Button" .. i]:setEnabled(false)
            self.ui["m_lockSprite" .. i]:setVisible(true)
        end
        -- 提示可扫荡的试炼难度
        if i <= maxPassedGroupId then
            self.ui["m_sdLabel" .. i]:setVisible(true)
            self.ui["m_sdLabel" .. i]:setString(getLang("4502096")) -- 4502096=可扫荡
        else
            self.ui["m_sdLabel" .. i]:setVisible(false)
        end

        if PveDataController:getInstance().isEndlessChallengeOpen() then
            self.ui.m_Label4:setString(getLang("52052078"))
            if self.passedMaxGroup == "1" then
                if i == 4 then
                    self.ui["m_Button" .. i]:setEnabled(true)
                    self.ui["m_lockSprite" .. i]:setVisible(false)
                elseif groupId > 0 and groupId ~= i then
                    self.ui["m_Button" .. i]:setEnabled(false)
                    self.ui["m_sdLabel" .. i]:setVisible(false)
                end
            end
            
        end
    end

    return true
end

function HeroPveLevelSelectView:onCloseButtonClick(pSender, event)
    PopupViewController:call("getInstance"):call("removePopupView", self)
    PopupViewController:call("getInstance"):call("goBackPopupView")
end

-- 设置关卡等级
function HeroPveLevelSelectView:setTraningLevel(type)
    PopupViewController:call("getInstance"):call("removePopupView", self)

    local PveDataController = require("game.Training.PveDataController")
    local groupId = atoi(PveDataController.getInstance().groupId)
    if PveDataController:getInstance().isEndlessChallengeOpen() and groupId > 0 and self.passedMaxGroup == "1" then
        local stage = PveDataController.getInstance().stage
        local stage_ = tonumber(stage)
        if stage_ > 0 then
            stage_ = (stage_ - 1) * 2 + 1
        else
            stage_ = 1
        end
        CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView", CCInteger:create(atoi(stage_)))
        CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")

        if type ~= 4 
        and (not PveDataController.getInstance().m_queueArray 
        or #PveDataController.getInstance().m_queueArray == 0)then
            local pveController = require("game.Training.PveController")
            pveController.getInstance():openHeroSelect()
        end
        return 
    end

    local cmd = Drequire("game.Training.command.PveSelectTrainingLevelCmd"):create(type, function(tbl)
            --"_cok_"      = "8668000091"
            --"addingTime" = "1526008717"
            --"groupId"    = "1"
            local PveDataController = require("game.Training.PveDataController")
            PveDataController.getInstance().groupId = tbl.groupId
            PveDataController.getInstance().stage = tbl.stage
            PveDataController.getInstance().maxStagePass = tbl.maxStagePass

            local stage_ = tonumber(tbl.stage)
            if stage_ > 0 then
                stage_ = (stage_ - 1) * 2 + 1
            else
                stage_ = 1
            end
            CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView", CCInteger:create(atoi(stage_)))

            local pveController = require("game.Training.PveController")
            pveController.getInstance():openHeroSelect()

        end)
    cmd:sendAndRelease()
end


function HeroPveLevelSelectView:onButton1Click(pSender, event)
    self:setTraningLevel(1)
end

function HeroPveLevelSelectView:onButton2Click(pSender, event)
    self:setTraningLevel(2)
end

function HeroPveLevelSelectView:onButton3Click(pSender, event)
    self:setTraningLevel(3)
end

function HeroPveLevelSelectView:onButton4Click(pSender, event)
    -- self:setTraningLevel(4)
    PopupViewController:call("getInstance"):call("removePopupView", self)
    utils.requestServer( 'endlessChall.getRoadView', nil, nil, function ( tbl )
        -- dump( tbl, 'endlessChall.getRoadView,,,' , 10)
        local PveDataController = require("game.Training.PveDataController")
        PveDataController.getInstance():refreshEndlessAllLevelBase(tbl)
    end )
end

function HeroPveLevelSelectView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))  
end

function HeroPveLevelSelectView:onExit()
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end 
end

function HeroPveLevelSelectView:updateTime()
    local now = WorldController:call("getInstance"):call("getTime")
    if PveDataController:getInstance().isEndlessChallengeOpen() and PveDataController:getInstance().endlessEndTime > now then
        local leftTime = PveDataController:getInstance().endlessEndTime - now
        self.ui.m_Label4:setString(getLang("52052110") .. format_time(leftTime/1000))
    end
end

return HeroPveLevelSelectView