---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 剧情任务描述视图类Cell
---------------------------------------------------------------------------------------------
local HP_BAR_WIDTH = 440
local TaskDesCell = class("TaskDesCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function TaskDesCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotDesCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function TaskDesCell:refreshCell(data)
    local info = data.data
	self.m_data = data
    self.m_state = info.state

    -- 0未完成 1 已完成 2已领取 3未解锁
    --self.ui.m_redDot:setVisible(false)
    self.ui.m_starSp:setVisible(false)
    if info.state == '3' then
        self.ui.m_stateSp:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo01.png"))
        self.ui.m_getBtn:setVisible(false)
    elseif info.state == '2' then
        self.ui.m_stateSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Entrance_PVE_icon_04.png"))
        self.ui.m_getBtn:setVisible(false)
    elseif info.state == '1' then
        self.ui.m_stateSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Entrance_PVE_icon_04.png"))
        self.ui.m_getBtn:setVisible(true)
        
    elseif info.state == '0' then
        self.ui.m_getBtn:setVisible(false)
        self.ui.m_stateSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Entrance_PVE_icon_04.png"))
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_stateSp, true)
    end
    -- 计算完成的任务数量
    local taskStateNum = 0
    for k, v in pairs(info.taskList) do
        local state = v.state
        if state == "1" or state == "2" then
            taskStateNum = taskStateNum + 1
        end
    end
    local localTaskStoryInfo = self.m_query:getLocalTaskStoryInfo(info.taskId)
    if localTaskStoryInfo then
        if localTaskStoryInfo.key_task == "1" then
            self.ui.m_starSp:setVisible(true)
        end
        self.ui.m_taskDes:setString(getLang(localTaskStoryInfo.name))
        self.ui.m_process:setString("("..taskStateNum.."/"..(#info.taskList)..")")
    end
    -- 领取奖励按钮状态
    if info.state == '1' or (info.state == '0' and taskStateNum >= #info.taskList )then
        self.ui.m_stateSp:setSpriteFrame(CCLoadSprite:call("loadResource", "Entrance_PVE_icon_04.png"))
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_stateSp, false)
        self.ui.m_getBtn:setVisible(true)
    else
        self.ui.m_getBtn:setVisible(false)
    end
    if self.ui.m_starSp:isVisible() then
        self.ui.m_taskDes:setPositionX(self.ui.m_starSp:getPositionX() + self.ui.m_starSp:getContentSize().width/2)
    else
        self.ui.m_taskDes:setPositionX(115)
    end
end
---------------------------------------------------------------------------------------------
-- onClickGet -- 点击领取按钮
---------------------------------------------------------------------------------------------
function TaskDesCell:onClickGet()
    local getTaskInfo = self.m_query:checkGetTaskRewardByType('1')
    if getTaskInfo.get == "0" then
        LuaController:flyHint("", "", getLang(getTaskInfo.des))
        return
    end
    PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(1, self.m_data.data.taskId,self.m_data.info.npcid,0)
end

function TaskDesCell:isTouchInNode(x, y, touchPoint)
	if touchPoint then self.m_touchPoint = touchPoint end
	if (isTouchInside(self.ui.m_getBtn, x, y)) then
		return true
	end

	return false
end
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 剧情任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskPlotCell = class("PveTaskPlotCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskPlotCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    -- 注册点击事件
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskPlotCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    -- 设置颜色
    self.ui.m_nameTxt:setColor(cc.c3b(255,227,131))
    self.ui.m_levelTxt:setColor(cc.c3b(255,255,254))
    self.ui.m_proTxt:setColor(cc.c3b(255,255,254))
    -- 头像、 名字、level、 exp
    local localPveNpcInfo = self.m_query:getLocalPveNpcInfo(info.npcId)
    if localPveNpcInfo then
        self.ui.m_nameTxt:setString(getLang(localPveNpcInfo.name))
        self.ui.m_headSp:setSpriteFrame(CCLoadSprite:call("loadResource", localPveNpcInfo.icon..".png"))
    end
    self.ui.m_levelTxt:setString("Lv."..info.level)
    local pveNpcLvInfo = self.m_query:getLocalPveNpcLvInfo(localPveNpcInfo.level_groupid,info.level)
    if pveNpcLvInfo and  pveNpcLvInfo.exp then
        local scale = tonumber(info.exp) / tonumber(pveNpcLvInfo.exp)
        if scale < 0 then scale = 0 end
        if scale > 1 then scale = 1 end
        --self.ui.m_progressBar:setScaleX(scale)
        self.ui.m_proTxt:setString(info.exp.."/"..pveNpcLvInfo.exp)
        self:setHpBarPro(self.ui.m_clipGreen,scale)
    end
    if pveNpcLvInfo.max_level then
        self.ui.m_proTxt:setString(getLang("260015"))
    end
    -- 任务列表
    local offset = 50
    local desHeight = 20 -- 描述cell的高度
    local taskNum = #info.npcTask --任务数量
    local data = {}
    for k, v in pairs(info.npcTask) do
		local info = self.m_query:getLocalTaskStoryInfo(v.taskId)
		if info then
			local group = {
				data = v,
				info = info
			}
			table.insert(data, group)
		end
	end
	table.sort(data, function(d1, d2)
		local data1 = d1.info
		local data2 = d2.info
        return tonumber(data1.order) < tonumber(data2.order) 
    end)
    for i = #data, 1, -1 do
        if tonumber(data[i].info.groupid) == tonumber(data[#data].info.groupid) then
            local cell = TaskDesCell:create()
            cell:refreshCell(data[i])
            self.ui.m_listNode:addChild(cell)
            cell:setPositionY(desHeight)
            desHeight = desHeight + offset
        end
    end
   
    -- 根据任务数量重新设置cell的大小
    self.ui.m_listNode:setContentSize(self.ui.m_listNode:getContentSize().width,desHeight)
    self:setContentSize(CCSize(self.ui.m_topNode:getContentSize().width, self.ui.m_listNode:getContentSize().height+ self.ui.m_topNode:getContentSize().height))
    -- 重新设置位置
    self.ui.m_topNode:setPositionY(self:getContentSize().height)
    self.ui.m_listNode:setPositionY(0)
    self.ui.m_bgTop:setContentSize(self:getContentSize())
    self.ui.m_bgBottom:setContentSize(self:getContentSize())
end

function PveTaskPlotCell:setParentNode(parentView)
    self.m_parentView = parentView
end

function PveTaskPlotCell:setHpBarPro(bar,pro)
    local rect = bar:getClippingRegion()
    rect.width = HP_BAR_WIDTH * pro
    bar:setClippingRegion(rect)
end

function PveTaskPlotCell:onTouchBegan(x, y)
    self.onTouch = nil
    if isTouchInside(self.ui.m_bgBottom,x,y) 
    and self.m_parentView.ui.m_content1 
    and self.m_parentView.ui.m_content1:isVisible() then
        self.onTouch = ccp(x,y)
        return true
    end
end

function PveTaskPlotCell:onTouchMoved(x, y)
    if self.onTouch then
        if ccpDistance(self.onTouch,ccp(x,y)) > 20 then
            self.onTouch = nil
        end
    end
end

function PveTaskPlotCell:onTouchEnded(x, y)
    if self.onTouch and ccpDistance(self.onTouch,ccp(x,y)) < 20 then
        local is_get = false
        local cellVec = self.ui.m_listNode:getChildren()
		if (#cellVec > 0) then
			for i = 1, #cellVec do
				local cell = cellVec[i]
				if (cell and cell:isTouchInNode(x, y, self.onTouch)) then
					--cell:onTouchBegan(x, y)
					is_get = true
                    return
				end
			end
		end
        if not is_get then
            local view = Drequire("game.PVE2023.PveTask.View.Plot.PveTaskPlotGroupLayer"):create( self.m_info)
            PopupViewController:addPopupInView(view)
        end
    end
end
return PveTaskPlotCell
