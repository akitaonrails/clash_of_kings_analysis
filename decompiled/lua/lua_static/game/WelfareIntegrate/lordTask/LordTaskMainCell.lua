-- @Author: yanwei
-- @Date: 2022-06-17 11:06:19
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-06-17 11:06:19
-- 主城领主任务的cell
local LordTaskMainCell = class('LordTaskMainCell', CCTableViewCell)
local Utils = Drequire('game.formationTrain.utils.Utils')

function LordTaskMainCell:create()
    local cell = LordTaskMainCell.new()
    CCBLoadFile('LordTaskMainCell', cell)
    cell:initView()
    return cell
end

function LordTaskMainCell:initView()
    self.control = LordTaskController:getInstance()
    self:registerTouch()
end

function LordTaskMainCell:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
          self:onTouchEnded(x, y)
        end
    end
    
    self.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:setSwallowsTouches(false)
end

function LordTaskMainCell:refreshCell(info, idx)
    -- body
    self.m_taskObj = info
    self.m_idx = idx
    local baseConfig = info.baseConfig
    local tpe = baseConfig.type -- 1主 2支 
    local img_type = 'lordTask_type_'..tpe..'.png'
    self.m_sprType:setSpriteFrame(CCLoadSprite:loadResource(img_type))
    self.m_lblName:setString(getLang(baseConfig.name))
    local des = {}
    local show_num = baseConfig.show_num
    if show_num == '1' then
        des = {'(', info.process, '/', baseConfig.task_num, ')'}
    end
    table.insert(des, getLang(baseConfig.des))
    self.m_lblDesc:setSystemFontSize(16)
    self.m_lblDesc:setString(table.concat(des, ''))
    self:adaptContent()
    local state = info.state
    self.m_sprFinish:setVisible(state == '1')
end

function LordTaskMainCell:adaptContent()
    local lblH = self.m_lblDesc:getContentSize().height
    if lblH>60 then
        self.m_lblDesc:setSystemFontSize(14)
    end
end

function LordTaskMainCell:cellTouch()
    --点击cell
    local state = self.m_taskObj.state
    if state == '1' then
        self.control:reqRewardTask(self.m_taskObj.taskId)
    elseif state == '0' then
        --前往
        self.control:jumpTask(self.m_taskObj.taskId)
        self.control:addClickTip(self.m_taskObj.taskId)
    end
end

function LordTaskMainCell:onTouchBegan( x,y )
    if self:isVisible(true) and  touchInside(self.m_touchLayer, x, y) then
        self:setScale(0.95)
        return true
    end
    
    return false
end
  
function LordTaskMainCell:onTouchEnded( x,y ) 
    if self:isVisible(true) and touchInside(self.m_touchLayer, x, y) then
        self:setScale(1.0)
        self:cellTouch()
    end
end

return LordTaskMainCell