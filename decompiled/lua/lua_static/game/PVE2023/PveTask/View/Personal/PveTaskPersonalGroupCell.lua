---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 个人成就任务视图类Cell
---------------------------------------------------------------------------------------------
local PveTaskPersonalGroupCell = class("PveTaskPersonalGroupCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskPersonalGroupCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPersonalGroupCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveTaskPersonalGroupCell:refreshCell(tbl)
    local info = tbl.info
    local data = tbl.data
    self.m_info = info
    self.m_data = data
  
    -- 名字、描述
    self.ui.m_nameTxt:setString(getLang(info.name))
    self.ui.m_desxt:setString(getLang(info.desc))
    self.ui.m_expTxt:setString(self:setValueNum(info.effect_num, info.num_type, info.num_show_type))
    self.ui.m_expTxt:setVisible(true)
    self.ui.m_redDot:setVisible(false)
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
        self.ui.m_redDot:setVisible(true)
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
    if info then
        if info.key_task == "1" then
            self.ui.m_starSp:setVisible(true)
            self.ui.m_nameTxt:setPositionX(self.ui.m_starSp:getPositionX() + self.ui.m_starSp:getContentSize().width/2)
        end
    end
    if data.state == '3' then
        self.ui.m_lock:setSpriteFrame(CCLoadSprite:call("loadResource", "ICON_suo01.png"))
        self.ui.m_lock:setVisible(true)
        self.ui.m_starSp:setPositionX(self.ui.m_lock:getPositionX() + self.ui.m_lock:getContentSize().width/2)
        self.ui.m_nameTxt:setPositionX(self.ui.m_starSp:getPositionX() + self.ui.m_starSp:getContentSize().width/2)
        self.ui.m_desxt:setString(getLang(info.unlock_desc, info.unlock_level))
        self.ui.m_expTxt:setVisible(false)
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
    self.ui.m_expTxt:setPositionY(totalHeight - 52 - 10)

    local spr = CCLoadSprite:call("createSprite", "BattleReportBG_fengexian.png")
    spr:setAnchorPoint(cc.p(0, 0))
    spr:setPosition(cc.p(self:getContentSize().width/2 - spr:getContentSize().width/2 ,h-10))
	self:addChild(spr)

    self.ui.m_bgTop:setContentSize(CCSize(self:getContentSize().width,self:getContentSize().height ))
    self.ui.m_bgBottom:setContentSize(CCSize(self:getContentSize().width,self:getContentSize().height))
end

---------------------------------------------------------------------------------------------
-- createTaskLabel -- 创建任务描述文本
---------------------------------------------------------------------------------------------
function PveTaskPersonalGroupCell:createTaskLabel(data,info,height)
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
function PveTaskPersonalGroupCell:onClickGet() 
    local getTaskInfo = self.m_query:checkGetTaskRewardByType('4')
    if getTaskInfo.get == "0" then
        LuaController:flyHint("", "", getLang(getTaskInfo.des))
        return
    end
    PveTaskMgr.getInstance():getTaskCommod():reqPveTaskReward(4, self.m_data.taskId,self.m_info.groupid,0) 

end
---------------------------------------------------------------------------------------------
-- setValueNum -- 设置作用号数值
---------------------------------------------------------------------------------------------
function PveTaskPersonalGroupCell:setValueNum(effect_num, num_type, num_show_type) 
    local figure = num_type == "2" and "-" or "+"
    local percent = num_show_type == "0" and "%" or ""
    return string.format("%s%s%s", figure, effect_num, percent) 
end
return PveTaskPersonalGroupCell
