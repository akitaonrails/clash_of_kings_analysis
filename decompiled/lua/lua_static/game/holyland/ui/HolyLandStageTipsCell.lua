local HolyLandStageTipsCell = class("HolyLandStageTipsCell", cc.Layer)

function HolyLandStageTipsCell:create()
    local cell = HolyLandStageTipsCell.new()
    Drequire("game.holyland.ui.HolyLandStageTipsCell_ui"):create(cell, 0)
    return cell
end

function HolyLandStageTipsCell:ctor()
    
end

function HolyLandStageTipsCell:setData(data,index)
    self.m_index = index
     local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
    if sf then
          self.ui.m_icon:setSpriteFrame(sf)
    end
  
    self.ui.m_stageName:setString(getLang(data.name))

    local textFomat1 = "<s 18><c BCBCBCff>"
	local textFomat2 = "<c FF3030ff>"
    local desc = getLang(data.des, textFomat2.."10"..textFomat1)

    local text = textFomat1..desc
	local label = IFHyperlinkText:call("create", text,cc.size(420, 0), false, false)
	label:setAnchorPoint(ccp(0,1))
	label:setPosition(cc.p(0,0))
	self.ui.m_labNode:removeAllChildren()
	self.ui.m_labNode:addChild(label)
	
    
    self:initTouchEvent()
end

function HolyLandStageTipsCell:setCallBack(callback)
    self.m_callback = callback
end

function HolyLandStageTipsCell:initTouchEvent()
    local function touchHandle( eventType, x, y )
        if type(x) ~= "number" then return end
        if eventType == "began" then
            self.pressDownPos = ccp(x,y)
            return touchInside(self.ui.m_pTouchLayer, x, y)
        elseif eventType == "ended" then
            if touchInside(self.ui.m_pTouchLayer, x, y) and ccpDistance(self.pressDownPos, ccp(x, y)) < 5 and self.m_callback then
                self.m_callback(self.m_index)
                self.pressDownPos = nil
                return true
            end
            return false
        end
    end

    self.ui.m_pTouchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTouchLayer:setTouchEnabled(true)
    self.ui.m_pTouchLayer:setSwallowsTouches(false)
end



function HolyLandStageTipsCell:onCancelClick()
    
end

function HolyLandStageTipsCell:onEnter()
    local time =   CCCommonUtilsForLua:getPropByIdGroup("data_config","san_cross_user","k3")
    local function playResult ()
       if self.m_callback then
            self.m_callback(self.m_index)
       end
	end
	runTimeDelayFunc(self, playResult, tonumber(time))
end

function HolyLandStageTipsCell:onExit()
    
end

return HolyLandStageTipsCell

