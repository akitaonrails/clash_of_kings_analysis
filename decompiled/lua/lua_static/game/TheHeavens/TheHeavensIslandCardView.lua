local TheHeavensIslandCardView = class("TheHeavensIslandCardView",
	function()
		return PopupBaseView:create()
	end
)

local cellType = {
	Island				= 1, -- 岛屿
    Island_army			= 2, -- 岛屿敌人
	Log					= 3, -- 日志
}

function TheHeavensIslandCardView:create(data,showType)
	local view = TheHeavensIslandCardView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensIslandCardView.ccbi",0,nil,true,{"onCloseButtonClick"})
	if view:initView(data,showType) then
		return view
	end
end

function TheHeavensIslandCardView:initView(data,showType)
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIslandPic1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensIslandPic2_face")
	for i = 1, 5 do
		local str = string.format('TheHeavensMonsterPic%d_face',i)
		CCLoadSprite:call("loadDynamicResourceByName",str)
	end 
	registerTouchHandler(self)
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	local dataCfg = data.cfg or {}
	local name = showType == cellType.Island_army and dataCfg.name or data.name
	local icon = showType == cellType.Island_army and dataCfg.pic_big or data.pic_big
	self.ui.m_lbName:setString(getLang(name))
	local sf = CCLoadSprite:call("getSF", icon..".png")
    if sf then
        self.ui.m_icon:setSpriteFrame(sf)
    end
	
	return true
end

function TheHeavensIslandCardView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_itemBg, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensIslandCardView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensIslandCardView:onCloseButtonClick()
	self:call("closeSelf")
end

return TheHeavensIslandCardView