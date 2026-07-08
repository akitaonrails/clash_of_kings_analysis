--@Description: 选择难度报名界面
--@Author: HanXiaoQiang
--@Date: 2019-12-18 11:35:45
--@LastEditTime: 2019-12-18 11:36:29
--@LastEditors: HanXiaoQiang

local CiviMiracleDefenceSignView = class("CiviMiracleDefenceSignView",PopupBaseView)

local chapterCellWidth = 220
local chapterCellHeight = 280


function CiviMiracleDefenceSignView:create()
    local view = CiviMiracleDefenceSignView.new()
    Drequire("game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceSignView_ui"):create(view)
    if view:initView() then
        return view
    end
end

function CiviMiracleDefenceSignView:initView()
    self.ctl = DataController.CiviMiracleDefenceController
    local nodeSize = self.ui.m_missionListNode:getContentSize()
    self.ui.m_missionName:setString(getLang("10300030"))
    self.ui.m_chapterName:setString("")
    self.ui.m_tipsLabel:setString(getLang("10300031"))

    self.chapterIndex = 1
    self.missionId = ""
    self.tableViewData = {}
    self.ui.m_signBtn:setEnabled(not self.ctl:getSigned())
    self.ui.m_chapterTabView._saveOriginOffset = true
    -- self.ui.m_chapterTabView:registerScriptHandler(function(tab, idx) return self:cellSizeForChapterTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self:parseXMLData()
    if self.chapterIndex >= 1 and self.chapterIndex <= #self.tableViewData then
        self.ui.m_missionName:setString(getLang(self.tableViewData[self.chapterIndex].groupName))
    end
    return true
end

function CiviMiracleDefenceSignView:onEnter()
    registerScriptObserver(self,self.signSuccess,CiviMiracleConstData.signSuccess)    
end

function CiviMiracleDefenceSignView:onExit()
    unregisterScriptObserver(self,CiviMiracleConstData.signSuccess) 
end

--@description:报名成功 
--@param : nil
--@return: nil
function CiviMiracleDefenceSignView:signSuccess()
    local function confirmFunc()        
        PopupViewController:call("goBackPopupView")
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshMainView)
        CCSafeNotificationCenter:postNotification(CiviMiracleConstData.refreshDetailNode)
    end
    YesNoDialog:call("show", getLang("10300039"), cc.CallFunc:create(confirmFunc))
end

--@description:解析配表数据 
--@param : nil
--@return: nil
function CiviMiracleDefenceSignView:parseXMLData()
    local XMLData = CCCommonUtilsForLua:getGroupByKey(CiviMiracleConstData.missionXMLName)
    local currentProcess = self.ctl:getMissionProcess()    
    local nextProcess = 2^30 --记录当前可以报名的未挑战难度
    self.tableViewData = {}

    local function processCellData(data)
        local res = {}
        res.group = data.group
        res.parent = self
        res.select = false
        res.groupName = data.group_name
        res.groupDesc = data.group_desc
        res.data = {}            
        return res
    end

    --根据group(从1开始连续，1,2,3...)进行划分
    for k,v in pairs(XMLData or {}) do
        local group = tonumber(v.group)
        local process = tonumber(v.index)      
        if nil == self.tableViewData[group] then
            self.tableViewData[group] = processCellData(v)   
        end

        if process <= currentProcess then
            v.state = CiviMiracleConstData.MissionType.Pass --已解锁      
        else
            if process < nextProcess then
                nextProcess = process   
                self.chapterIndex = group             
            end
            v.state = CiviMiracleConstData.MissionType.Unlock --未解锁
        end
        v.select = false
        v.parent = self
        table.insert( self.tableViewData[group].data, v )
    end

    table.sort( self.tableViewData, function(a,b) 
        return a.group < b.group
    end)

    for k,v in pairs(self.tableViewData) do
        table.sort( v.data, function(a,b)
            return tonumber(a.level) < tonumber(b.level)
        end)
        v.select = self.chapterIndex == k
        for _,cell in pairs(v.data or {}) do
            if tonumber(cell.index) == nextProcess then
                self.missionId = cell.id
                cell.select = true
                cell.state = CiviMiracleConstData.MissionType.Sign --可报名            
            end
        end
    end
    self.ui:setTableViewDataSource("m_chapterTabView",self.tableViewData)
    self.ui.m_chapterTabView:setContentOffset(ccp(-200*(self.chapterIndex-1)+75,0))
    self.ui:setTableViewDataSource("m_missionTabView",self.tableViewData[self.chapterIndex].data)
    self.ui.m_chapterName:setString(getLang(self.tableViewData[self.chapterIndex].groupDesc))
    self.maxOffset = self.ui.m_chapterTabView:maxContainerOffset()
    self.minOffset = self.ui.m_chapterTabView:minContainerOffset()
end


--@description:点击不同难度章节处理 
--@param : nil
--@return: nil
function CiviMiracleDefenceSignView:onSelectChapter(index)
    if self.chapterIndex ~= index and self.tableViewData[index] then
        self.chapterIndex = index
        for k,v in pairs(self.tableViewData) do
            v.select = index == tonumber(v.data[1].group)
        end
    end
    self.ui:setTableViewDataSource("m_chapterTabView",self.tableViewData)
    self.ui:setTableViewDataSource("m_missionTabView",self.tableViewData[index].data)
    self.ui.m_chapterName:setString(getLang(self.tableViewData[index].groupDesc))
    self.ui.m_missionName:setString(getLang(self.tableViewData[index].groupName))
end

--@description:选择关卡id 
--@param : nil
--@return: nil
function CiviMiracleDefenceSignView:onSelectMission(missionId)    
    if self.missionId ~= missionId then
        for k,v in pairs(self.tableViewData[self.chapterIndex].data or {}) do
            v.select = v.id == missionId
        end
        self.missionId = missionId
        self.ui:setTableViewDataSource("m_missionTabView",self.tableViewData[self.chapterIndex].data)
    end
end

function CiviMiracleDefenceSignView:onClickRight()
    if self.chapterIndex < #self.tableViewData then        
        self:onSelectChapter(self.chapterIndex + 1)
        local curOffset = ccp(-200*(self.chapterIndex-1)+105,0)
        self.ui.m_chapterTabView:setContentOffsetInDuration(curOffset,0.2)       
    end
end

function CiviMiracleDefenceSignView:onClickLeft()
	if self.chapterIndex > 1 then        
        self:onSelectChapter(self.chapterIndex - 1)
        local curOffset = ccp(-200*(self.chapterIndex-1)+105,0)
        self.ui.m_chapterTabView:setContentOffsetInDuration(curOffset,0.2)
    end
end


--@description: 点击开启
--@param : nil
--@return: nil
function CiviMiracleDefenceSignView:onClickSign()
    if self.missionId == "" then
        LuaController:flyHint("", "", getLang("E000004"))
        return
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	--跳转加入联盟
	if not playerInfo:call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
		return
    end
    --权限 
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    if rank < CiviMiracleConstData.allianceRankLimit then
        YesNoDialog:show(getLang("10300040"))
        return
    end

    --联盟奇迹未建完
    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
    if not CiviMiracleManager.isMiracleBuildComplete() then
        LuaController:flyHint("", "", getLang("10300041"))
        return 
    end
    
    --检查通过
    local function confirmFunc()        
        self.ctl:sendReqServerCmd(CiviMiracleConstData.MESSAGE_TYPE[2],{missionId ="41801001"})
        self.ui.m_signBtn:setEnabled(false)        
    end
    local dia = YesNoDialog:call("show", getLang("10300037"), cc.CallFunc:create(confirmFunc))
    dia:call("showCancelButton")
end

function CiviMiracleDefenceSignView:cellSizeForChapterTable( tab, idx )
    local data = self.tableViewData[idx+1]
    if data and data.onSelect then
        return chapterCellWidth,chapterCellHeight
    end
    return chapterCellWidth,chapterCellHeight
end

return CiviMiracleDefenceSignView