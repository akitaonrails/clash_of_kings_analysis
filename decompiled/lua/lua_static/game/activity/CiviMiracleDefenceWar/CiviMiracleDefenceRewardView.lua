--@Description: 守卫奖励展示
--@Author: HanXiaoQiang
--@Date: 2019-12-17 20:38:44
--@LastEditTime: 2019-12-17 20:38:55
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceRewardView = class("CiviMiracleDefenceRewardView",PopupBaseView)

local CiviMiracleDefenceRewardCell = Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceRewardCell")

local CellWidth = 640
local CellTitleHeight = 68
local CellRewardHeight = 70
local CellInfoHeight = 0--150

function CiviMiracleDefenceRewardView:create()
    local view = CiviMiracleDefenceRewardView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceRewardView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceRewardView:initView()
    self.ctl = DataController.CiviMiracleDefenceController

    self.ui.m_personalScore:setString(getLang("10300010",self.ctl:getPersonalScore()))
    self.ui.m_allianceScore:setString(getLang("10300011",self.ctl:getAllianceScore()))
    -- self.ui.m_currentLevel:setString(getLang("10300012"))
    -- self.ui.m_tableView._saveOriginOffset = true
    self:checkRewardCache()
    self:setRewardData()
    return true
end

--@description:设置奖励显示 
--@param : nil
--@return: nil
function CiviMiracleDefenceRewardView:setRewardData()
    if self.reqRewardCount > 0 then
        return
    end
    table.sort( self.rewardData, function ( a,b )
        return tonumber(a.id) < tonumber(b.id)
    end )
    self.ui:setTableViewDataSource("m_tableView",self.rewardData)
end

--@description:检查rewardId内容 
--@param : nil
--@return: nil
function CiviMiracleDefenceRewardView:checkRewardCache()   
    local rewardIdList = {}
    self.rewardIds = {}
    self.rewardData = {}    
    local XMLData = CCCommonUtilsForLua:getGroupByKey(CiviMiracleConstData.rewardXMLName)
    for k,v in pairs(XMLData) do
        v.isOpen = false
        v.parent = self
        self.rewardData[#self.rewardData+1] = v
    end
    
    for _,v in ipairs(self.rewardData) do
        self.rewardIds[v.reward] = nil == self.rewardIds[v.reward] and 0 or self.rewardIds[v.reward]
        local rewards = GlobalData:call("getCachedRewardData", v.reward)
        rewards = arrayToLuaTable(rewards)
        if #rewards == 0 then
            self.rewardIds[v.reward] = self.rewardIds[v.reward] + 1
            rewardIdList[#rewardIdList+1] = v.reward
        else
            v.rewardNum = #rewards
        end            
    end
    self.reqRewardCount = #rewardIdList
    if #rewardIdList > 0 then        
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    else
        self:setRewardData()
    end
end

function CiviMiracleDefenceRewardView:onEnter( )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end        
        if self.rewardIds[rewardId] and self.rewardIds[rewardId] > 0 then
            self.reqRewardCount = self.reqRewardCount - self.rewardIds[rewardId]
            if self.reqRewardCount <= 0 then
                self:checkRewardCache()            
            end
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_GET_REWARD_DETAIL_BACK)
end

function CiviMiracleDefenceRewardView:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

--overwrite cellsize
function CiviMiracleDefenceRewardView:cellSizeForTable(tab, idx)
    local data = self.rewardData[idx+1]
    if data.isOpen then
        return CellWidth, CellTitleHeight + CellInfoHeight + CellRewardHeight * data.rewardNum
    else
        return CellWidth, CellTitleHeight
    end
end

function CiviMiracleDefenceRewardView:setCellOpenState(index,state)
    local data = self.rewardData[index]
    if data then        
        data.isOpen = state
        local offset = self.ui.m_tableView:getContentOffset()
        if state then
            offset.y = offset.y - (CellInfoHeight + CellRewardHeight * data.rewardNum)            
        else
            offset.y = offset.y + CellInfoHeight + CellRewardHeight * data.rewardNum
        end
        self:setRewardData()
        self.ui.m_tableView:setContentOffset(offset)
    end
end

return CiviMiracleDefenceRewardView


