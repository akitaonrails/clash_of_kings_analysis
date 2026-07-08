local superClass = Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell")
local DragonSoulTaskCell = class("DragonSoulTaskCell",superClass)


-- 119043=白色
-- 119044=绿色
-- 119045=蓝色
-- 119046=紫色
-- 119047=橙色
-- 119048=金色
-- 119049=红色
local function ColorDialog (words)
    local config = {
        white = 119043,
        green = 119044,
        blue = 119045,
        purple = 119046,
        orange = 119047,
        gold = 119048,
        red = 119049
    }
    return config[words] and getLang(config[words]) or words, config[words] ~= nil
end

--点击按钮
function DragonSoulTaskCell:onGetButtonClick()
    if self.state == 1 then
        return
    end
    if self.canGetRwd then
        -- self.parent:sendFinishTask(self.taskId)

        -- self.ui.m_getButton:setEnabled(false)
        -- self.ui.m_btnLabel:setString(getLang("176038"))         --176038=已领取
    else
        PopupViewController:call("removeLastPopupView")
        -- cclog("self.jump_type, self.jumpTarget",self.jump_type, self.jumpTarget)
        CCCommonUtilsForLua.jumpToTarget(self.jump_type, self.jumpTarget)
    end
end

function DragonSoulTaskCell:refreshCell(info,idx)    
    -- dump(info,"hxq cell info is ")
    local rewardNum = info.rewardNum
    self:initSize(rewardNum)
    local taskTime = tonumber(info.task_time) or 1
    local txt = info.task_dialog
    -- local txt = getLang(name,param)
    if info.task_dialog_num then
        local param
        if tonumber(info.task_dialog_num) then
            param = math.floor(tonumber(info.task_dialog_num) / taskTime) -- task_time代表时间单位,可能数值单位不同,此处进行转换
        else
            param = ColorDialog(info.task_dialog_num)
        end
        
        local arr = {param}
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
    -- if self.state == 0 then
        self.ui.m_getButton:setEnabled(true)
        if process >= targetNum then            
            self.canGetRwd = true
            self.ui.m_getButton:setEnabled(false)
            self.ui.m_btnLabel:setString(getLang("9200713"))     --176036=已发放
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
    -- else
    --     self.ui.m_getButton:setEnabled(false)
    --     self.ui.m_btnLabel:setString(getLang("9200713") .. ":" .. self.state)         --176038=已领取
    -- end
end

function DragonSoulTaskCell:create()
    local cell = superClass.new()
    cell.refreshCell = self.refreshCell
    cell.onGetButtonClick = self.onGetButtonClick
    Drequire("game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell_ui"):create(cell)
    return cell
end

return DragonSoulTaskCell
