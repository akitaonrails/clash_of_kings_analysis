
local PveHeroCardCell = class("PveHeroCardCell", 
	function() 
		return cc.TableViewCell:create()
	end
)

PveHeroCardCell.__index = PveHeroCardCell

function PveHeroCardCell:create(data,type,delegate)
	MyPrint("-------call PveHeroCardCell:create -----")
	local view = PveHeroCardCell.new()
	if view:initBase(data,type,delegate) == true then
		return view
	end
	return nil
end

function PveHeroCardCell:initBase(data,type,delegate) 
    self.data = data 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveHeroSelectCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveHeroCardCell loadccb error")
        return false
    end
    self:addChild(nodeccb)
    self:initTouch()    
    self:setInfo(data)
    self.delegate = delegate
    self.m_leadLabel:setString(getLang("175825")) -- 175825=英雄加成
    self.m_belowLabel:setString("+"..tostring(self.data.leadForce))

    -- self:setSelected(true)
    return true
end

function PveHeroCardCell:setInfo( data )
    self.id = data.id
    local name  = CCCommonUtilsForLua:getPropByIdGroup("general_base",self.id, "name")
    local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",self.id, "pic")..".png"
    local level = string.format("Lv.%d",data.level) 
    local type = data.type
    self.m_nameLabel:setString(getLang(name))
    local headIcon = CCLoadSprite:call("createSprite", picName)
    headIcon:setScale(1.2)
    headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    self.m_picNode:removeAllChildren()
    self.m_picNode:addChild(headIcon)
    headIcon:setPositionY(25)
    self.m_yesSpr:setVisible(false)
    self.m_sel2:setVisible(false)
    self.m_lvLabel:setString(level)
    
    self.removeSelected  = false 
    self.selected = self:isHeroSelected(self.id)

    self.headIcon = headIcon

    self:setSelected(self.selected)
end

function PveHeroCardCell:isHeroSelected( id )
    local PveController = require("game.Training.PveController")
    local heroSelect = PveController:getInstance():getSelectedHero()
    dump(heroSelect, "isHeroSelected")
    if heroSelect == nil then 
        return false 
    end 
    if heroSelect[id] == 1 then 
        return true
    end
    return false 
end
function PveHeroCardCell:initTouch( ... )
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            --self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end


function PveHeroCardCell:onTouchBegan(x, y)
    if touchInside(self.m_bg, x, y) then 
        self.removeSelected = false
        return true
    end
    return false
end

function PveHeroCardCell:onTouchMoved(x, y)
    self.removeSelected = true
end
function PveHeroCardCell:onTouchEnded(x, y)
    if self.removeSelected then 
        return 
    end

    local visible = self.m_yesSpr:isVisible()
    self:setSelected(not visible)
end

function PveHeroCardCell:setSelected( selected)

    --Dprint("@@ setSelected",selected)
    local PveController = require("game.Training.PveController")

    if selected then

        if PveController:getInstance():setHeroSelect(self.id) then
            self.m_yesSpr:setVisible(selected)
            self.m_sel2:setVisible(selected)

            CCSafeNotificationCenter:postNotification("heroSelectChange")

            if self.headIcon then
                CCCommonUtilsForLua:call("setSpriteGray", self.headIcon, false)
            end
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("4502081"))
        end

    elseif selected == false then 
         PveController:getInstance():setHeroUnSelect(self.id)
         self.m_yesSpr:setVisible(false)
         self.m_sel2:setVisible(false)

        CCSafeNotificationCenter:postNotification("heroSelectChange")

        if self.headIcon then
            CCCommonUtilsForLua:call("setSpriteGray", self.headIcon, true)
        end
    end
    if self.delegate ~= nil then 
        local add = self.data.leadForce
        self.delegate:refresh(add)
    end
end

return PveHeroCardCell