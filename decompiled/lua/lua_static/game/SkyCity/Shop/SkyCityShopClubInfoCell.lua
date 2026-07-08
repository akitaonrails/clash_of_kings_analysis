

local SkyCityShopClubInfoCell = class("SkyCityShopClubInfoCell", cc.Layer)

function SkyCityShopClubInfoCell:create()
    local view = SkyCityShopClubInfoCell.new()
	Drequire("game.SkyCity.Shop.SkyCityShopClubInfoCell_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityShopClubInfoCell:initView()
    return true
end

function SkyCityShopClubInfoCell:refreshCell(data, idx)
	self.ui.m_node1:setVisible(false)
	self.ui.m_node2:setVisible(false)
    if data.type == 1 then
		self.ui.m_node1:setVisible(true)
		self.ui.m_label1:setString(getLang(("52802137")))
		self.ui.m_label2:setString(getLang(("52802138")))
		self.ui.m_label3:setString(getLang(("52802139")))
		for i=1,3 do
			self.ui["m_label"..i]:setColor(cc.c3b(137, 137, 137))
		end
	elseif data.type == 3 then
		self.ui.m_node2:setVisible(true)
	else
		self.ui.m_node1:setVisible(true)
		self.ui.m_label1:setString("#"..data.sid)
		self.ui.m_label2:setString(data.name)
		self.ui.m_label3:setString(data.buyNum)
		local playerInfo = GlobalData:call("getPlayerInfo")
		local uid = playerInfo:getProperty("uid")
		for i=1,3 do
			if data.uid == uid then
				self.ui["m_label"..i]:setColor(cc.c3b(18, 195, 38))
			else
				self.ui["m_label"..i]:setColor(cc.c3b(189, 189, 189))
			end
		end
	end
end

function SkyCityShopClubInfoCell:onClick()
	CCSafeNotificationCenter:postNotification("SkyCityShopClubInfoView:onUsersAddClick")
end

return SkyCityShopClubInfoCell