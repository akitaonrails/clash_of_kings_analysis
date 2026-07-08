
local KingChangePalaceSkinCell = class('KingChangePalaceSkinCell', function() return cc.Layer:create()   end)
-- CCTableViewCell:new()
KingChangePalaceSkinCell.__index = KingChangePalaceSkinCell

function KingChangePalaceSkinCell:create(info, idx)
    local cell = KingChangePalaceSkinCell.new()
    cell.ctrl = require("game.palace.KingChangePalaceController"):getInstance()
    Drequire("game.palace.KingChangePalaceSkinCell_ui"):create(cell)
    cell.data = info
    return cell
end

function KingChangePalaceSkinCell:onEnter()
    self:refreshCell(self.data)
    registerScriptObserver(self, self.updateBg, "KingChangePalace_changeSelectSkin")
    registerScriptObserver(self, self.updateSkin, "KingChangePalace_updateSkin")
    self:registerTouch()
    -- self.ui.m_btn:setSwallowsTouches(false) 
end

function KingChangePalaceSkinCell:onExit(  )
    unregisterScriptObserver(self, "KingChangePalace_changeSelectSkin")
    unregisterScriptObserver(self, "KingChangePalace_updateSkin")
end

function KingChangePalaceSkinCell:refreshCell(info , idx)
    self.id = info.id

    self.ui.m_state:setString(getLang("169629"))
    self.ui.m_actNode:setVisible( self.id == self.ctrl:getCurUseSkinId())

    -- 按钮的图标是通过真实皮肤拼接出来的，一个皮肤有两张图
    CCLoadSprite:call("doResourceByCommonIndex", tonumber(info.picture), true)
    -- CCLoadSprite:call("releaseDynamicResourceByName", "Common_"..info.picture)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_"..info.picture)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_"..info.picture.."_face")

    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", "throne_tower_"..info.picture..".png"))
    self.ui.m_icon:setAnchorPoint(ccp(0.5, 0))
    self.ui.m_towerPic:setSpriteFrame(CCLoadSprite:call("loadResource",  "throne_"..info.picture..".png"))
    self.ui.m_towerPic:setAnchorPoint(ccp(0.5, 0))

    local scaleValue = 0.25

    self.ui.m_icon:setScale(scaleValue,scaleValue)
    self.ui.m_towerPic:setScale(scaleValue,scaleValue)


    local offestStr = getKingChangePalaceOffset({name=info.picture})
    local offest = string.split(offestStr, ",")
    self.ui.m_towerPic:setPositionY(-65)
    self.ui.m_icon:setPositionY( (tonumber(offest[1]) - tonumber(offest[2]))*scaleValue -65 )

    self:updateBg()
end

-- function KingChangePalaceSkinCell:onSelectClick()
--     self.ctrl:changeSelectSkin(self.id)
--     self:updateBg()
-- end


function KingChangePalaceSkinCell:updateSkin()
    self:updateBg()
    self.ui.m_actNode:setVisible( self.id == self.ctrl:getCurUseSkinId())
end

function KingChangePalaceSkinCell:updateBg()
    local selected = self.id == self.ctrl:getCurSelectSkinId()
    self.ui.m_selectedFlag:setVisible( selected )
end

function KingChangePalaceSkinCell:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(false)
  
  end

function KingChangePalaceSkinCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside( self.ui.m_touchLayer, x ,y) then
		return true
	end
	return false
end

function KingChangePalaceSkinCell:onTouchEnded (x, y)
    if not  touchInside(  self.ui.m_touchLayer, x, y) then
        return
    end
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 20
	end
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return
	end
    self.ctrl:changeSelectSkin(self.id)
    self:updateBg()
end

return KingChangePalaceSkinCell