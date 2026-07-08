
local HolyLandLookOverView = class("HolyLandLookOverView", PopupBaseView)

function HolyLandLookOverView:create(data)
    local view = HolyLandLookOverView.new()
    Drequire("game.holyland.ui.HolyLandLookOverView_ui"):create(view, 1)
    view:initView(data)
	return view
end

function HolyLandLookOverView:ctor()
  
end

function HolyLandLookOverView:initView(data)
    self.ui.m_titleText:setString("部队详情")
	
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle(eventType, x, y)
        if type(x) ~= "number" then return end
		if eventType == "began" and not isTouchInside(self.ui.m_touchLayer, x, y) then
            self:closeSelf()
		end
        return false
    end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

	local helpCount = 0
	for key, v in pairs(data.defHelpArray) do
		helpCount = helpCount + 1
	end
	self.ui.m_numTxt:setString("城内防御方："..data.defNum.."    ".."城内援助方："..helpCount)

	local doWangeWar = "宣战点"
	for key, v in pairs(data.info.declareWarNodeIds) do
		doWangeWar = doWangeWar .. v.dwNodeId..",集结人数："..v.assembleArmy.."; 宣战点"
	end
	self.ui.m_pLabelTTF1:setString(doWangeWar)
    return true
end

function HolyLandLookOverView:createTableView()
	
end

function HolyLandLookOverView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function HolyLandLookOverView:onCloseButtonClick()
    self:closeSelf()
end

function HolyLandLookOverView:onEnter()
	
end

function HolyLandLookOverView:onExit()
	
end

return HolyLandLookOverView