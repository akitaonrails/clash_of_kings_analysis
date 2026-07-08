-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 协作合作任务接受确认框-来自聊天

local GiantDragonCooperationConfirm = class("GiantDragonCooperationConfirm", PopupBaseView)

function GiantDragonCooperationConfirm:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonCooperationConfirm.ccbi",0,nil,true,
    {"onClickBtnCancel", "onClickBtnOK"})
	self:initView(params)
end

function GiantDragonCooperationConfirm:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonCooperationConfirm:initView(params)
    self.m_data = params
    self:registerTouchFuncs()
    self:getMgrIns():getEvent('refreshCooperation'):add(self.refreshView,self)
    self:getMgrIns():getEvent('onAcceptLineBack'):add(self.onAcceptLineBack,self)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang('confirm'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, getLang('cancel_btn_label'))

    self:getMgrIns():reqLineData(params.lineUUId)
end

function GiantDragonCooperationConfirm:refreshView(data)
    local titleTbl = self:getMgrIns():getShareTxtTbl()
    local groupTxtTbl = self:getMgrIns():getGroupTxtTbl()
    local curGourpIdx = atoi(data.groupIndex)
    local taslTxt = table.concat({getLang(groupTxtTbl[curGourpIdx][1]), ' ', getLang(groupTxtTbl[curGourpIdx][2])})
    self.ui.m_labelTask:setString(taslTxt)
    self.ui.m_labelTitle:setString(getLang(titleTbl[curGourpIdx]))

    self.ui.m_labelConfirm:setString(getLang('52247023'))
    self.ui.m_labelContent:setString(getLang('52247024'))

    local allProcess = self:getMgrIns():getLineDataAllProcess(data)
    if allProcess == 4 then
        processTxt = getLang('107519')
    else
        processTxt = table.concat({getLang('52247006'), ':', allProcess, '/4'})
    end
    self.ui.m_labelProcess:setString(processTxt)
    self.m_allProcess = allProcess
end

-- 点击确定
function GiantDragonCooperationConfirm:onClickBtnOK( pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local validTime = atoi(self.m_data.validTime) / 1000
    local curTime = getTimeStamp()
    if validTime < curTime then
        LuaController:flyHint("", "", getLang("682036"))
        local function delay_req()
            self:closeSelf()
            local chatType = self:getMgrIns():parseChatChanel(atoi(self.m_data.channelType))
            ChatController:call("openChatViewUI", chatType)
        end
        performWithDelay(self,delay_req, 1)
        return
    end
	self:getMgrIns():reqAcceptLine(self.m_data.lineUUId, self.m_data.nodeIndex,self.m_data.server, self.m_data.validTime)
end

-- 点击取消
function GiantDragonCooperationConfirm:onClickBtnCancel(  )
	self:closeSelf()
    local chatType = self:getMgrIns():parseChatChanel(atoi(self.m_data.channelType))
    ChatController:call("openChatViewUI", chatType)
end

function GiantDragonCooperationConfirm:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonCooperationConfirm:onTouchMoved(x, y)
end

function GiantDragonCooperationConfirm:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        local chatType = self:getMgrIns():parseChatChanel(atoi(self.m_data.channelType))
        ChatController:call("openChatViewUI", chatType)
        self:closeSelf()
    end
end

function GiantDragonCooperationConfirm:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GiantDragonCooperationConfirm:onCleanup()
    self:getMgrIns():getEvent('refreshCooperation'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('onAcceptLineBack'):remove(self.onAcceptLineBack,self)
end

function GiantDragonCooperationConfirm:onAcceptLineBack(tbl)
    if type(tbl) ~= "boolean" and not table.isNilOrEmpty(tbl) and tbl.errorStatus == 'S9000' then
        LuaController:flyHint("", "", getLang("52247025"))
        self:closeSelf()
        return
    end
    local function delay_req()
        self:closeSelf()
        local chatType = self:getMgrIns():parseChatChanel(atoi(self.m_data.channelType))
        ChatController:call("openChatViewUI", chatType)
    end
    performWithDelay(self,delay_req,1)
end

return GiantDragonCooperationConfirm