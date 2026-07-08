--7日签到好礼界面

local JourneyOfKingCell = class("JourneyOfKingCell", function () return CCTableViewCell:new() end)
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
function JourneyOfKingCell:create()
    local cell = JourneyOfKingCell.new()
    Drequire("game.ThemeGuide.JourneyOfKingCell_ui"):create(cell, 0)
    cell:registerTouch()
    return cell
end


function JourneyOfKingCell:refreshCell(config, idx)
    self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.group_icon..".png"))
    
    self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.group_icon..".png"))
   self:setSelect(config.isSelect)
    self.index = idx+1
    local configs = ThemeGuideCtl:getKingsJourneyConfig()
    self.ui.m_sprLine1:setVisible( self.index == #configs)
    self.ui.m_sprLine:setVisible( self.index < #configs)
end
function JourneyOfKingCell:setSelect(is)
    if not self.selectPar then
        local ani = Utils.createSpine( "JOKSelect","animation")
        if ani then
            ani:setScale(1.2)
            self.ui.m_nodeSelect:addChild(ani)
            self.selectPar = ani
        end
    end
    if  self.selectPar then
        self.selectPar:setVisible(is)
    end
    local scale = is and 0.7 or 0.5
    self.ui.m_sprIcon:setScale(scale)
end

function JourneyOfKingCell:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        end
     end
     self.ui.m_layerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(true)
end
function JourneyOfKingCell:onTouchBegan( x,y )
    if  self.ui.m_layerTouch:isVisible(true) and touchInside(  self.ui.m_layerTouch, x, y) then
        ThemeGuideCtl:getEvent('msg_JourneyOfKingCell_touch'):emit(self.index)
        return true
    end
    return false

end

function JourneyOfKingCell:onEnter(  )
   
end
function JourneyOfKingCell:onExit(  )
  
end


return JourneyOfKingCell