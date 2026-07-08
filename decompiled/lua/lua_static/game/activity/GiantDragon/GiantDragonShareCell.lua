-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 协作任务分享cell

local GiantDragonShareCell = class("GiantDragonShareCell", cc.TableViewCell)

function GiantDragonShareCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonShareCell.ccbi",0,nil,true,
    {'onClickShare','onClickPicBtn'})
end

function GiantDragonShareCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonShareCell:refreshCell( info, idx )
    self.m_info = info
    self.ui.m_iconBase:setVisible(info.channelType == 2)
    local btnTxt = ''

    self.m_nextShareTime = 0
    local saveKey = "GiantDragonShare_" .. info.channelId
    local nextShareTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
    self.ui.m_btnShare:setEnabled(nextShareTime < getTimeStamp())
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnShare, getLang('151340'))
    if nextShareTime > getTimeStamp() then
        self.m_nextShareTime = nextShareTime
        self:updateTimer()
    end
    self.m_saveKey = saveKey

    if info.channelType == 2 then
        btnTxt = info.friendInfo:getProperty("name")
        local picPath = info.friendInfo:getProperty("pic")
        if string.isNilOrEmpty(picPath) then
            picPath = "g044.png"
        else
            picPath = picPath .. ".png"
        end
        local picVer = info.friendInfo:getProperty("picVer")
        local picfraId = ""
        local uid = info.friendInfo:getProperty("uid")
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, picPath, picfraId, picVer, 68)
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(headIcon)
    else
        btnTxt = info.channelType == 0 and getLang('182045') or getLang('167502')
    end
    self.ui.m_desInfo:setString(btnTxt)
end

function GiantDragonShareCell:onClickShare()
    if table.isNilOrEmpty(self.m_info) then
        return
    end
    self:getMgrIns():sendMessageToChat(self.m_info.channelType, self.m_info.channelId, 
    self.m_info.titleTxtId, self.m_info.taskTxtId)
    local limitTime = self:getMgrIns():getShareTimeLimit()
    if limitTime > 0 then
        self.ui.m_btnShare:setEnabled(false)
        self.m_nextShareTime = getTimeStamp() + limitTime
        cc.UserDefault:getInstance():setIntegerForKey(self.m_saveKey, self.m_nextShareTime)
        LuaController:flyHint("", "", getLang("111137"))
        self:updateTimer()
    end
end

function GiantDragonShareCell:onClickPicBtn()
    if self.m_info.channelType == 2 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        local uid = self.m_info.friendInfo:getProperty("uid")
        dict:setObject(CCString:create(uid), "uid")
        -- PopupViewController:call("removeLevel4PopupView")
        PopupViewController:call("removeLastPopupView")
        LuaController:call("openPopViewInLua", dict)
    end
end

function GiantDragonShareCell:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    local curTime = getTimeStamp()
    if not self.m_nextShareTime or self.m_nextShareTime < curTime then
        self.ui.m_btnShare:setEnabled(true)
        return
    end
    self.timerId = XEvtTimer:createCounterTimer(self.m_nextShareTime, function(last)
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_btnShare:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnShare, getLang('151340'))
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnShare, format_time(last))
        end
    end)
end

function GiantDragonShareCell:onEnter()
    self:updateTimer()
end

function GiantDragonShareCell:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

return GiantDragonShareCell