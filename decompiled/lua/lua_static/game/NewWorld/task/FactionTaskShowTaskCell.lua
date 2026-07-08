-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 装备强化狂欢任务列表cell类

local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell")
local FactionTaskShowTaskCell = class("FactionTaskShowTaskCell",superClass)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

local function ColorDialog (words)
    local config = {
        white = 119043,     -- 119043=白色
        green = 119044,     -- 119044=绿色
        blue = 119045,      -- 119045=蓝色
        purple = 119046,    -- 119046=紫色
        orange = 119047,    -- 119047=橙色
        gold = 119048,      -- 119048=金色
        red = 119049,        -- 119049=红色
    }
    return config[words] and getLang(config[words]) or words, config[words] ~= nil
end

function FactionTaskShowTaskCell:create()
    local cell = FactionTaskShowTaskCell.new()
	utils.getExtendClass( "Template_ui" ):create(cell,"FactionTaskShowTaskCell.ccbi",1,nil,true,{
		"onGetButtonClick", "onClickBtnGo"}
	)
    cell:initSize(rewardNum)
    return cell
end

function FactionTaskShowTaskCell:initSize(num)
    self.ui.m_bgPic:setScaleY(0.7)
    self.ui.m_iconBg:setContentSize(cc.size(610, 100))
    self.ui.m_iconNodeUp:removeAllChildren()
    self.ui.m_iconNodeDown:removeAllChildren()
    self.ui.m_titleNode:removeAllChildren()
    self.ui.m_btnNode:setPositionY(42)
    self.ui.m_countLabel:setPositionY(135)
    self.ui.m_titleNode:setPosition(cc.p(20, 135))
    -- self.ui.m_countLabel:setDimensions(120, 0)
end

function FactionTaskShowTaskCell:refreshCell(info,idx)
    self.ui.m_iconNodeDown:removeAllChildren()
    self.ui.m_titleNode:removeAllChildren()
    local rewardNum = info.rewardNum
    local taskTime = tonumber(info.task_time) or 1
    -- local txt = info.task_dialog
    local txt = getLang(info.task_dialog, tostring(info.targetNum))
    txt = "<s18>"..txt
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(380,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,0.5))
    contentLabel:setPosition(ccp(-10,0))
    local ts = contentLabel:getContentSize()
    self.ui.m_titleNode:addChild(contentLabel)
    self.rewardId = info.rewardId
    self.rewardDouble = info.rewardDouble

    self:setRewardIcon()

    local oriy = self.ui.m_iconNodeDown.m_oriY
    if not oriy then
        oriy = self.ui.m_iconNodeDown:getPositionY()
        self.ui.m_iconNodeDown.m_oriY = oriy
    end

    local bottomEdge,topEdge = self.ui.m_titleNode:getPositionY() - ts.height,oriy + 35
    local dy = math.numInRange(bottomEdge - topEdge,-30,0)
    self.ui.m_iconNodeDown:setPositionY(oriy + dy)
    
    self.parent = info.parent
    self.taskId = info.id
    self.jump_type = tonumber(info.task_go_type)
    self.jumpTarget = tostring(info.task_go)
    local process = math.floor(tonumber(info.process) / taskTime)
    local targetNum = math.floor(tonumber(info.targetNum) / taskTime)
    
    self.ui.m_countLabel:setString(getLang("176035",tostring(process),tostring(targetNum)))
    self.state = info.state
    self.btn_show = info.btn_show or "1" --默认配置了跳转
    self.ui.m_getButton:setVisible(true)
    self.ui.m_btnGo:setVisible(false)
    if self.state == 0 then
        self.ui.m_getButton:setEnabled(true)
        if process >= targetNum then            
            self.canGetRwd = true
            self.ui.m_btnLabel:setString(getLang("176036"))     --176036=领取奖励
        else
            self.canGetRwd = false
            self.ui.m_getButton:setEnabled(false)
            self.ui.m_btnLabel:setString(getLang("176036")) --176036=领取奖励
        end
    else
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    end
end


function FactionTaskShowTaskCell:setRewardIcon()
    local rwd = GlobalData:call("getCachedRewardData", self.rewardId)
    local rwdData = arrayToLuaTable(rwd)
    if self.rewardDouble then
        for _, v in pairs(rwdData) do
            if v.value then
                v.value.num = atoi(v.value.num) * 2
            end
		end
    end
    self.ui.m_iconNodeDown:removeAllChildren()
    local lbColor = self.rewardDouble and cc.c3b(33, 255, 6) or cc.c3b(255, 255, 255)
    local n1 = utils.getMultiRewardNode(rwdData,{520,"icon_kuang.png",
            80,100,1,{lbColor,18} , 6})
    self.ui.m_iconNodeDown:addChild(n1)
end

return FactionTaskShowTaskCell
