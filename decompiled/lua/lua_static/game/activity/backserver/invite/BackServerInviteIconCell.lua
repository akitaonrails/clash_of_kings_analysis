--[[********************************************************************************************
 ***                                        COK - 回归服                                      ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        回归服 列表cell                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BackServerInviteIconCell = class("BackServerInviteIconCell",
function()
    return cc.Layer:create()
end
)

 --[[********************************************************************************************
 * create -- 创建                                                                               *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIconCell:create(idx)
	local cell = BackServerInviteIconCell.new()
	Drequire("game.activity.backserver.invite.BackServerInviteIconCell_ui"):create(cell)
	return cell
end

 --[[********************************************************************************************
 * refreshCell -- 刷新数据                                                                       *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIconCell:refreshCell(info, idx)
    local data = string.split(info, ";")
    
    local frame = CCLoadSprite:call("getSF", data[1].. ".png" )
	if frame then
		self.ui.m_Icon:setSpriteFrame(frame)
	end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_Icon, 70 , true)

    self.tips = data[2]

    local function touchHandle (eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
end

 --[[********************************************************************************************
 * showTips -- 弹出描述                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function BackServerInviteIconCell:showTips()
    local params = {}
    params.title = getLang("138056")
    params.info = getLang(self.tips)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function BackServerInviteIconCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_Icon, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
	return false
end

function BackServerInviteIconCell:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_Icon, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
        self:showTips()
    end
end

return BackServerInviteIconCell