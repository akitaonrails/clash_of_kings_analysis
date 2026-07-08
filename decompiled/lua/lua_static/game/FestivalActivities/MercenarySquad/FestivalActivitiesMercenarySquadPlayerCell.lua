
-- 组员头像cell
local FestivalActivitiesMercenarySquadPlayerCell = class("FestivalActivitiesMercenarySquadPlayerCell",
	function() 
		return cc.Layer:create()
	end
)

function FestivalActivitiesMercenarySquadPlayerCell:create(idx)
	local view = FestivalActivitiesMercenarySquadPlayerCell.new()
	Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadPlayerCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function FestivalActivitiesMercenarySquadPlayerCell:initView()
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function FestivalActivitiesMercenarySquadPlayerCell:onEnter( )

end

function FestivalActivitiesMercenarySquadPlayerCell:onExit( )
	
end

function FestivalActivitiesMercenarySquadPlayerCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_layerTouch, x, y) then
		self.m_tp = ccp(x, y)
		return true
	end

	return false
end

function FestivalActivitiesMercenarySquadPlayerCell:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
end

function FestivalActivitiesMercenarySquadPlayerCell:refreshCell(info, idx)
	-- dump(info, "FestivalActivitiesMercenarySquadPlayerCell:refreshCell", 10)
	self.m_info = info
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_sprPlus:setVisible(false)
	self.ui.m_nodeInfo:setVisible(false)
	if self.m_info.pic then
		self.ui.m_nodeInfo:setVisible(true)
        local picName = self.m_info.pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 65)
        self.ui.m_iconSpNode:addChild(pic)

        local picVer = atoi(self.m_info.picVer)
        local uid = self.m_info.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_iconSpNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 65, true)
        end
    else
        self.ui.m_sprPlus:setVisible(true)
	end

	self.ui.m_lblName:setString(self.m_info.name or "")
	fitMarqueeStyle(self.ui.m_lblName)
end

return FestivalActivitiesMercenarySquadPlayerCell