--[[ 
    通用邮件
    @author: Awen
    @date: 2020-06-15
 ]]
local MailNewAllianceBossNotice = class("MailNewAllianceBossNotice", function() return PopupBaseView:create() end)
local json = require("CommonLib.dkjson")

function MailNewAllianceBossNotice.create(mailInfo)
    local view = MailNewAllianceBossNotice.new()
    Drequire("game.Mail.MailNewAllianceBossNotice_ui"):create(view, 5)
    if view:initView(mailInfo) == false then
        return nil
    end
    return view
end

function MailNewAllianceBossNotice:initView(mailInfo)
    -- Dprint("MailNewAllianceBossNotice:initView")
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.isGetReward = false

    registerTouchHandler(self)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)

    local ctrl = require("game.allianceBossNew.NewAllianceBossController").getInstance()
    local mailType = self.mailInfo:getProperty("type")
    local mailTitle = self.mailInfo:getProperty("title")
    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    local content = mailInfo:getProperty("contents")
    local vector = string.split(content,"|")
    if #vector == 2 then
        local bossName = "boss"
        local bossConfig = ctrl:getBossConfigById(vector[2])
        if bossConfig then
            bossName = getLang(bossConfig.boss_name)
        end
         self.ui.m_desLab:setString(getLang(vector[1],bossName))
    elseif #vector >= 3 then
        local bossName = "boss"
        local time = CCCommonUtilsForLua:call("timeStampToDate", tonumber(vector[2])/1000)
        local bossConfig = ctrl:getBossConfigById(vector[3])
        if bossConfig then
            bossName = getLang(bossConfig.boss_name)
        end
        self.ui.m_desLab:setString(getLang(vector[1],time,bossName))
      
    end
   
   -- self.ui.m_damagPpoints:setString(getLang("52793291","boss",CC_CMDITOA(jsonObj.totalKillCount)))

   

    -- 标题2
    self.ui.m_labelTitle:setString(mailTitle)
    -- 日期
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))
  

    if self.mailInfo:getProperty("isReadContent") then
        --self:refreshView()
    else
        MailController:call("readMailFromServer", mailUid, tostring(mailType))
        GameController:call("getInstance"):call("showWaitInterface")
    end

   
    self.ui.m_nodeArrow:setVisible(false)
    if isFunOpenByKey("mail_optimize") then
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.ui.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowRight:setVisible(false)
                end
            end
        end
    end
    return true
end

function MailNewAllianceBossNotice:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
end

function MailNewAllianceBossNotice:onExit()
    unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
end

-- 点击跳转
function MailNewAllianceBossNotice:onClickBtnGoto(param)
    local point = WorldController:call("getPointByIndex", tonumber(self.pointId))
	if SceneController:call("getCurrentSceneId") == 11 then
		WorldMapView:call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", 11, false, true, tonumber(self.pointId))
	end
	PopupViewController:call("forceClearAll", true)
end


-- 点击删除邮件
function MailNewAllianceBossNotice:onClickBtnDelete()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    if self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.mailInfo:getProperty("save") ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end

    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.mailInfo:getProperty("uid"), tostring(self.mailInfo:getProperty("type")))
        PopupViewController:call("goBackPopupView")
    end ), false)
end



function MailNewAllianceBossNotice:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailNewAllianceBossNotice:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailNewAllianceBossNotice:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

return MailNewAllianceBossNotice
