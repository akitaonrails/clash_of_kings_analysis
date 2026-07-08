
-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 协作任务页面

local GiantDragonCooperation = class("GiantDragonCooperation", PopupBaseView)

local SHOP_NUM = 3
function GiantDragonCooperation:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonCooperation.ccbi",0,nil,true,
    {"onClickBtnGet", "onClickLineTaskRwd"})
	self:initView(params)
end

function GiantDragonCooperation:initView(params)
    self:registerTouchFuncs()
    self.m_groupData = params.groupData
    self.m_params = params
    self:getMgrIns():getEvent('refreshCooperation'):add(self.refreshCooperation,self)
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:initStaticTxt()
    self:initAnimAndParNode( )

    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if not table.isNilOrEmpty(lineData) then
        if lineData.groupIndex ~= params.groupData.groupIndex then 
            if not self:getMgrIns():checkGroupUuidValid(params.groupData) then
                self.ui.m_btnLineTaskRwd:setEnabled(false)
                LuaController:flyHint("", "", getLang("101465"))
                return
            end
            self:getMgrIns():reqLineData(params.groupData.lineUUId)
        elseif params.refreshData then
            self:getMgrIns():reqLineData(lineData.lineUUId, true)
        else
            self:refreshCooperation(lineData)
        end
    elseif params.refreshData and self:getMgrIns():checkGroupUuidValid(params.groupData) then
        self:getMgrIns():reqLineData(params.groupData.lineUUId)
    end
end

function GiantDragonCooperation:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonCooperation:refreshPlayerNodes()
    local playNodes = self.m_playNodeTbl or {}
    for idx = 1, 4 do
        local nodeName = 'm_playerNode' .. idx
        local _node = playNodes[idx] 
        local params = {
            pareIns = self,
            groupData = self.m_groupData,
            lineData = self.m_lineData,
        }
        if not _node then
            _node = Drequire('game.activity.GiantDragon.GiantDragonCooperationNode'):create(params, idx)
            self.ui[nodeName]:removeAllChildren()
            self.ui[nodeName]:addChild(_node)
            table.insert(playNodes, _node)
        else
            _node:refreshCell(params, idx)
            _node:updateTimer()
        end
    end
    self.m_playNodeTbl = playNodes
end

function GiantDragonCooperation:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_taskTitle, '52247002'},
        {self.ui.m_taskDes, '52247007'},
        {self.ui.m_taskName, '52247008'},
        -- {self.ui.m_gotText, '164236'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

    local groupTxtTbl = self:getMgrIns():getGroupTxtTbl()
    local curGourpIdx = atoi(self.m_groupData.groupIndex)
    local titleTxt = table.concat({getLang(groupTxtTbl[curGourpIdx][1]), ' ', getLang(groupTxtTbl[curGourpIdx][2])})
    self.ui.m_groupTitleTxt:setString(titleTxt)
end

function GiantDragonCooperation:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function GiantDragonCooperation:initAnimAndParNode( )
end

function GiantDragonCooperation:refreshView(data)
    if not table.isNilOrEmpty(data) then
        self.m_data = data
    end
    if self.m_lineData then
        local groupList = data.taskGroup.groupList
        local groupData = groupList[tonumber(self.m_lineData.groupIndex)]
        if groupData.lineAwardStatus == '1' then
            self.ui.m_taskGetTxt:setString(getLang('164236'))
            self.ui.m_getBtn:setEnabled(false)
        end
        self.m_groupData = groupData
    end
end

function GiantDragonCooperation:refreshCooperation(data)
    if not table.isNilOrEmpty(data) then
        self.m_lineData = data
    end

    local myLineNodeData = self:getMgrIns():getMyLineNodeData(data)
    if table.isNilOrEmpty(myLineNodeData) then
        --当前协作任务找不到自己信息就是被踢了
        LuaController:flyHint("", "", getLang("52247012"))
    else
        local taskData = self:getMgrIns():getTaskDataById(myLineNodeData[1])
        if not table.isNilOrEmpty(taskData)  then
            local process = atoi(taskData.process)
            local targetNum = atoi(taskData.targetNum)
            if atoi(taskData.task_type) == 53 or atoi(taskData.task_type) == 161 then
                -- 任务类型53  后端是使用加速多少秒，前端要转换
                process = math.floor(process/60)
                targetNum = math.floor(targetNum/60)
            end
            local dialog = table.concat({getLang(taskData.name, targetNum), '        ', string.format("%d/%d", process, targetNum)})
            self.ui.m_taskDialog:setString(dialog)
        end
        local processCount = self:getMgrIns():getLineDataAllProcess(data)
        self.ui.m_getBtn:setVisible(processCount == 4)
        if processCount == 4 then
            self.ui.m_taskGetTxt:setString(getLang('164234'))
        else
            local curTime = getTimeStamp()
            local endTime = atoi(myLineNodeData[2]) / 1000
            local lastTime = endTime - curTime
            local txt_id = '52247011'
            if myLineNodeData[3] == '0' then
                txt_id = lastTime < 0 and '52247012' or'52247010'
            end
            local txt = table.concat({getLang('52247009'), ': ', getLang(txt_id)})
            self.ui.m_taskGetTxt:setString(txt)
        end
    end

    if self.m_groupData.lineAwardStatus == '1' then
        self.ui.m_getBtn:setVisible(true)
        self.ui.m_taskGetTxt:setString(getLang('164236'))
        self.ui.m_getBtn:setEnabled(false)
    end

    self:refreshPlayerNodes()
end

function GiantDragonCooperation:onCleanup()
    self:getMgrIns():getEvent('refreshCooperation'):remove(self.refreshCooperation,self)
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function GiantDragonCooperation:onEnter()

end

function GiantDragonCooperation:onExit()

end

function GiantDragonCooperation:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function GiantDragonCooperation:onTouchMoved(x, y)
end

function GiantDragonCooperation:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y)==false then
        self:closeSelf()
    end
end

function GiantDragonCooperation:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonCooperation:onClickBtnGet(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:getMgrIns():reqGetReward(3, self.m_lineData.groupIndex)
end

function GiantDragonCooperation:onClickLineTaskRwd(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    local ownerUid = self.m_lineData.uid1
    local myUid = PlayerInfoController:getUid()
    local rewardData = self:getMgrIns():getCurDataMem('rewardList')[atoi(self.m_lineData.groupIndex)]
    local rewardId = ownerUid == myUid and rewardData.createRewardId or rewardData.assistorRewardId
    local rwd_data = self:getMgrIns():getRewards(rewardId)
    local isSpecial, parseData = self:getMgrIns():checkSpecialReward(rwd_data)
    if isSpecial then
        local view = Drequire("commonView.RewardListShowViewAll"):create(parseData)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
        view:setRateBtnStatus(false)
        PopupViewController:addPopupView(view)
    end
end

return GiantDragonCooperation
