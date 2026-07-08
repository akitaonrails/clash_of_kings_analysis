-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 装备强化狂欢任务列表cell类

local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell")
local ExtendBuildTaskCell = class("ExtendBuildTaskCell",superClass)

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

function ExtendBuildTaskCell:refreshCell(info,idx)    
    -- dump(info,"hxq cell info is ")
    local rewardNum = info.rewardNum
    self:initSize(rewardNum)
    local taskTime = tonumber(info.task_time) or 1
    local txt = info.task_dialog
    local pa_Index = info.parent.selectIndex
    self.selectIndex = pa_Index
    -- local txt = getLang(name,param)
    if info.task_dialog_num then
        local param
        if tonumber(info.task_dialog_num) then
            param = math.floor(tonumber(info.task_dialog_num) / taskTime) -- task_time代表时间单位,可能数值单位不同,此处进行转换
        else
            param = ColorDialog(info.task_dialog_num)
        end
        
        local arr
        if pa_Index == 1 then
            arr = {(info.task_desc_type == "1" and utils.getItemNameByItemId(param) or utils.getBuildNameById(param)) or param}
        elseif pa_Index == 2 then
            local itemName = utils.getItemNameByItemId(param)
            arr = {itemName or param}
        elseif pa_Index == 3 then
            if txt == "9461424" or txt == "9461425" then
                arr = {utils.getBuildNameById(param) or param}
            else
                arr = {param}
            end
        end
        for i = 1, 10 do
            local words = info["task_dialog_num" .. i]
            if words then
                words = ColorDialog(words)
                table.insert(arr, words)
            else
                break;
            end
        end
        txt = getLang(txt, unpack(arr))
    else
        txt = getLang(txt)
    end
    txt = "<s18>"..txt
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(400,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,1.0))
    contentLabel:setPosition(ccp(-10,10))
    local ts = contentLabel:getContentSize()
    self.ui.m_titleNode:addChild(contentLabel)
    self.rewardId = info.rewardId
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
            if self.btn_show == "1" then
                self.ui.m_getButton:setVisible(false)
                self.ui.m_btnGo:setVisible(true)
                self.ui.m_btnLabel:setString(getLang("176037")) --176037=前往
            else
                self.ui.m_getButton:setEnabled(false)
                self.ui.m_btnLabel:setString(getLang("176036")) --176036=领取奖励
            end
        end
    else
        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    end
end

function ExtendBuildTaskCell:create()
    local cell = ExtendBuildTaskCell.new()
    Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell_ui"):create(cell)
    return cell
end

--点击按钮
function ExtendBuildTaskCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    if self.canGetRwd then
        self.parent:sendFinishTask(self.taskId)

        self.ui.m_getButton:setEnabled(false)
        self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    else
        if self.selectIndex == 1 then
            local buildId = FunBuildController:call("getMaxLvBuildByType", tonumber(self.jumpTarget))
            if not DataController.ExtensionDataController:checkBuildExtensionIsOpen(buildId) then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461410"))
            end
        end
        PopupViewController:call("removeLastPopupView")
        CCCommonUtilsForLua.jumpToTarget(1, self.jumpTarget)
    end
end

return ExtendBuildTaskCell
