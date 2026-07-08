---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 剧情任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskPlotGroupCell = class("PveTaskPlotGroupCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotGroupCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)

end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:refreshCell(tbl)
    local info = tbl.info
    local data = tbl.data
    self.m_info = info
    self.m_data = data
    -- 设置颜色
    self.ui.m_nameTxt:setColor(cc.c3b(249,255,97))
    self.ui.m_expTxt:setColor(cc.c3b(222,222,222))
    self.ui.m_desxt:setColor(cc.c3b(150,137,109))
    --self.ui.m_proTxt:setColor(cc.c3b(255,255,254))
    -- 名字、 exp、描述
    self.ui.m_nameTxt:setString(getLang(info.name))
    self.ui.m_desxt:setString(getLang(info.desc))
    self.ui.m_expTxt:setString("+"..info.npc_exp.."EXP")
    -- 计算完成的任务数量
    local taskStateNum = 0
    for k, v in pairs(data.taskList) do
        local state = v.state
        if state == "1" then
            taskStateNum = taskStateNum + 1
        end
    end
    -- 领取奖励按钮状态
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("9461629")) -- 9461629=领取
    if data.state == '1' or (data.state == '0' and taskStateNum >= #data.taskList )then
        self.ui.m_getBtn:setEnabled(true)
    else
        self.ui.m_getBtn:setEnabled(false)
    end
    if data.state == '2' then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("9461630")) -- 9461630=已领取
    end
    -- 特殊任务 显示锁图标 星星图标
    self.ui.m_nameTxt:setPositionX(20)
    self.ui.m_starSp:setVisible(false)
    self.ui.m_lock:setVisible(false)
    local localTaskStoryInfo = self.m_query:getLocalTaskStoryInfo(data.taskId)
    if localTaskStoryInfo then
        if localTaskStoryInfo.key_task == "1" then
            self.ui.m_starSp:setVisible(true)
            self.ui.m_nameTxt:setPositionX(self.ui.m_starSp:getPositionX() + self.ui.m_starSp:getContentSize().width/2)
        end
    end
    if data.state == '3' then
        self.ui.m_lock:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo01.png"))
        self.ui.m_lock:setVisible(true)
        self.ui.m_starSp:setPositionX(self.ui.m_lock:getPositionX() + self.ui.m_lock:getContentSize().width/2)
        self.ui.m_nameTxt:setPositionX(self.ui.m_starSp:getPositionX() + self.ui.m_starSp:getContentSize().width/2)
    end
  
    -- 任务描述列表
    local offset = 30
    local taskNum = #data.taskList --任务数量
    local taskNodeHeight = offset*taskNum -- 描述cell的高度
    local height = taskNodeHeight
    self.ui.m_taskNode:setContentSize(CCSize(self.ui.m_taskNode:getContentSize().width,taskNodeHeight))
    for key, v in pairs(data.taskList) do
        local taskInfo = self.m_query:getLocalPveTaskNewInfo(v.taskId)
        self:createTaskLabel(v,taskInfo,height) 
        height = height - offset
    end
    -- 重新设置cell的大小(32:m_desxt距离顶部的距离 )
    local desxtH = self.ui.m_desxt:getContentSize().height + 52
    local totalHeight = 10 + desxtH + self.ui.m_listNode:getContentSize().height + taskNodeHeight + 40
    local h = totalHeight - 10
    self:setContentSize(CCSize(self.ui.m_topNode:getContentSize().width,  totalHeight))
    -- 重新设置位置
    self.ui.m_topNode:setPositionY(h)
    h = h - desxtH
    self.ui.m_taskNode:setPositionY(h-20)
    h = h - self.ui.m_taskNode:getContentSize().height - 10
    self.ui.m_listNode:setPositionY(h)
    self.ui.m_getBtn:setPositionY( self.ui.m_listNode:getPositionY() -  self.ui.m_listNode:getContentSize().height / 2 - 15)
    self.ui.m_desxt:setPositionY(totalHeight - 52 - 10)

    local spr = CCLoadSprite:call("createSprite", "BattleReportBG_fengexian.png")
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(self:getContentSize().width/2 - spr:getContentSize().width/2 ,h-10))
	self:addChild(spr)

    self.ui.m_bgTop:setContentSize(CCSize(self:getContentSize().width,self:getContentSize().height ))
    self.ui.m_bgBottom:setContentSize(CCSize(self:getContentSize().width,self:getContentSize().height))
    self.m_rewards = info.reward
     self:checkRewardIds()
    --self:showRewards()
    
end

---------------------------------------------------------------------------------------------
-- showRewards -- 显示奖励
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:showRewards()
    local rewardData = {}
    XEvtTimer:getRewardById(self.m_rewards, function(rwdData) 
        local data = {}
        for _, item in ipairs(rwdData) do
            table.insert(data, 1, {
                type = item.type,
                value = {
                    itemId = item.value.id,
                    num = item.value.num,
                }
            })
        end
        table.sort(data, function(d1, d2)
            local data1 = tonumber(d1.value.itemId)
            local data2 = tonumber(d2.value.itemId)
            return data1 > data2
        end)
        self.ui.m_listNode:removeAllChildren()
        local n1 = utils.getMultiRewardNode(data, { 450, "icon_kuang.png", 80, 100, 1, {cc.c3b(255, 255, 255), 11}, 6})
        self.ui.m_listNode:addChild(n1)
    end)

    -- local getRwTbl = function ()
	-- 	XEvtTimer:getRewardById(self.m_rewards, function(rwdData)
    --         rewardData = rwdData
    --     end)
	-- end

	-- local function callback()
	-- 	if #rewardData == 0 then
	-- 		getRwTbl()
	-- 	end
    --     doRefresh()
    -- end
    -- getRwTbl()
    -- performWithDelay(self, callback, 0.5)
end
---------------------------------------------------------------------------------------------
-- checkRewardIds -- 检索奖励
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:checkRewardIds()
    local rewardArr = {}
    local rwd = GlobalData:call("getCachedRewardData", self.m_rewards)
    local rwdData = arrayToLuaTable(rwd)
    if #rwdData == 0 then
        table.insert(rewardArr,self.m_rewards)
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    else
        self:showRewards()
    end
end
---------------------------------------------------------------------------------------------
-- createTaskLabel -- 创建任务描述文本
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:createTaskLabel(data,info,height)
    local color = tonumber(data.num) >= tonumber(info.num) and cc.c3b(188,188,188) or cc.c3b(137,137,137)
    local label = CCLabelIF:call("create1", getLang(info.desc,info.num,info.para1,info.para2))
    label:call("setFontSize", 20)
    label:call("setColor",color)
    label:setAnchorPoint(ccp(0, 1))
    label:setPosition(0,height)
	--self.ui.m_taskNode:addChild(label)
    local nameStr = getLang(info.desc,info.num,info.para1,info.para2)
	local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=420, height=25}, 20, 8)
    labelName:setPosition(ccp(0, height))
    labelName:setAnchorPoint(ccp(0, 1))
    labelName:setColor(color)
    labelName:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.ui.m_taskNode:addChild(labelName, 2)
   -- utils.attachBgToLabel(labelName)

    local num = tonumber(data.num) >  tonumber(info.num) and info.num or data.num
    local process = CCLabelIF:call("create1", num.."/"..info.num)
    process:call("setFontSize", 20)
    process:call("setColor",color)
    process:setAnchorPoint(ccp(1, 1))
    process:setPosition(self.ui.m_taskNode:getContentSize().width +70,height)
	self.ui.m_taskNode:addChild(process)
end
---------------------------------------------------------------------------------------------
-- onClickGet -- 点击领取按钮
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupCell:onClickGet() 
    local getTaskInfo = self.m_query:checkGetTaskRewardByType('1')
    if getTaskInfo.get == "0" then
        LuaController:flyHint("", "", getLang(getTaskInfo.des))
        return
    end
    PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(1, self.m_data.taskId,self.m_info.npcid,0) 

end
return PveTaskPlotGroupCell
