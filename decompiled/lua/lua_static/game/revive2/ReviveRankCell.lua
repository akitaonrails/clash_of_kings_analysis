--[[ 
    流亡者之塔-排行榜单元格
 ]]
local ReviveRankCell = class("ReviveRankCell", function()
	return cc.Layer:create()
end)

function ReviveRankCell:create()
	local view = ReviveRankCell.new()
	Drequire("game.revive2.ReviveRankCell_ui"):create(view, 0)
	return view
end

function ReviveRankCell:refreshCell(info, idx)
	-- dump(info, "ReviveRankCell:refreshCell")
	-- 序号
	self.ui.m_numspr1:setVisible(idx == 0)
	self.ui.m_numspr2:setVisible(idx == 1)
	self.ui.m_numspr3:setVisible(idx == 2)
	if idx > 2 then
		self.ui.m_labelIndex:setString(idx+1)
	else
		self.ui.m_labelIndex:setString("")
	end

	-- 头像
	self.ui.m_nodeHead:removeAllChildren()

	local pic = info.pic
	if not pic or pic == "0" then
		pic = "g044.png"
	else
		pic = pic .. ".png"
	end

	local head = CCLoadSprite:call("createSprite", pic)
	head:setScale(0.5)
	self.ui.m_nodeHead:addChild(head)

	-- 名称
	self.ui.m_labelName:setString(info.name)

	-- 联盟
	if info.alliancename then
		self.ui.m_labelAlliance:setString(getLang("102161") .. ": " .. info.alliancename) -- 102161=联盟
	end

	-- 数量
	self.ui.m_labelNum:setString(CC_CMDITOA(info.num))
end

return ReviveRankCell