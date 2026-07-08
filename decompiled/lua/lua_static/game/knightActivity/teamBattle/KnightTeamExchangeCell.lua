--交换位置列表cell
local KnightTeamExchangeCell = class("KnightTeamExchangeCell",cc.Node)

--系统默认同意倒计时
local s_auto_time = 8

function KnightTeamExchangeCell:ctor(controller,parent,info,idx)    
    utils.getExtendClass( "Template_ui" ):create(self,"KnightTeamExchangeCell.ccbi",0,nil,true,
    {"onClickNoBtn","onClickYesBtn"})
    self.m_info = info
    self.m_index = idx
    self.m_controller = controller
    self.m_parent = parent
    self.m_autoExecute = CCCommonUtilsForLua:isFunOpenByKey("knight_arena_3v3_accept")
    self:initCell()
end

function KnightTeamExchangeCell:getPlayerInfoByUid(uid)
    local pInfo
    local attList = self.m_controller._attTeamPlayerList or {}
    for k, v in pairs(attList) do
        if v.uid == uid then
            pInfo = v
            break
        end
    end
    return pInfo
end

function KnightTeamExchangeCell:initCell()
    local pInfo = self:getPlayerInfoByUid(self.m_info.fromUid)
    if pInfo then
        local name = pInfo.name == "" and "???" or pInfo.name
        self.ui.m_playerName:setString(name)
    end
    --682003=当前目标：{0}
    self.ui.m_pLabelTTF19:setString(getLang("682003",self.m_info.fromIndex))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_yesbtn, getLang("682059"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_nobtn, getLang("682060"))
end

function KnightTeamExchangeCell:onEnter()
    self:registerBattleUpdate()
end

function KnightTeamExchangeCell:onExit()
    self:unregisterBattleUpdate()
end

function KnightTeamExchangeCell:registerBattleUpdate( )
    if self.m_entryId then
        self:unregisterBattleUpdate()
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
end

--销毁定时器
function KnightTeamExchangeCell:unregisterBattleUpdate( )
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function KnightTeamExchangeCell:update(dt)
    local lessTime = s_auto_time + self.m_info.reqTime - getTimeStamp()
    
    if self.m_autoExecute then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_yesbtn, getLang("681999",lessTime))
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_nobtn, getLang("682005",lessTime))
    end

    if lessTime < 0 then
        if self.m_autoExecute then
            LuaController:flyHint("", "", getLang("682009"))
            self:onClickYesBtn()
        else
            self:onClickNoBtn()
        end
    end
end

function KnightTeamExchangeCell:onClickNoBtn()
    self.m_controller:doExchangePos(self.m_info.fromUid,self.m_info.toUid,self.m_info.fromIndex,self.m_info.toIndex,true) 
    self.m_parent:removeCellByIndex(self.m_index)       
end

function KnightTeamExchangeCell:onClickYesBtn()       
    self.m_controller:doExchangePos(self.m_info.fromUid,self.m_info.toUid,self.m_info.fromIndex,self.m_info.toIndex)
    --清空下数据
    self.m_controller.m_reqExchangeRecordData = {}
    self.m_parent:removeFromParent()
end

return KnightTeamExchangeCell