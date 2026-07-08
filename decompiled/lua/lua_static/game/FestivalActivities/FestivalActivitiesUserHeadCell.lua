local FestivalActivitiesUserHeadCell =
	class(
	"FestivalActivitiesUserHeadCell",
	function()
		return cc.Layer:create()
	end
)

function FestivalActivitiesUserHeadCell:create()
	local cell = FestivalActivitiesUserHeadCell.new()
	Drequire("game.FestivalActivities.FestivalActivitiesUserHeadCell_ui"):create(cell, 0)
	cell:initView()
	return cell
end

function FestivalActivitiesUserHeadCell:initView()
	self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function FestivalActivitiesUserHeadCell:refreshCell(data, idx)
	self.data = data
	self.ui.m_headNode:removeAllChildren()

	local pic = data and data.pic
	if not pic or pic == "0" then
		pic = "g044.png"
	else
		pic = pic .. ".png"
	end

	local head = CCLoadSprite:call("createSprite", pic)
	head:setScale(0.5)
	self.ui.m_headNode:addChild(head)
end

function FestivalActivitiesUserHeadCell:onClickPicBtn()
	if self.data and self.data.uid then
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
		local dict = CCDictionary:create()
		dict:setObject(CCString:create("GeneralsPopupView"), "name")
		dict:setObject(CCString:create(self.data.uid), "uid")
		LuaController:call("openPopViewInLua", dict)
	end
end

return FestivalActivitiesUserHeadCell