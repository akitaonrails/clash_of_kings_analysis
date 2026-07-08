

local SkyCityShopClubCell = class("SkyCityShopClubCell", cc.Layer)

function SkyCityShopClubCell:create()
    local view = SkyCityShopClubCell.new()
	Drequire("game.SkyCity.Shop.SkyCityShopClubCell_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityShopClubCell:initView()
    
    return true
end


function SkyCityShopClubCell:refreshCell(data, idx)
    if self.col1 ~= nil then 
        self.col1:stopUpdateLeftTime()
        self.col1:setVisible(false)
    end
    if self.col2 ~= nil then 
        self.col2:stopUpdateLeftTime()
        self.col2:setVisible(false)
    end
    for i, v in ipairs(data) do
        local node = self:createNode(v.col, i)
        node:setVisible(true)
        node:refreshData(v)
    end
end

function SkyCityShopClubCell:createNode(col, index)
    if col == "1" then 
        if self.col1 == nil then 
            self.col1 = Drequire("game.SkyCity.Shop.SkyCityShopClubCellNode"):create(cc.size(620, 350))
        else
            self.col1:resetView(cc.size(620, 350))
        end
        self.ui.m_node1:addChild(self.col1)
        return self.col1
    end

    if col == "2" then
        if index == 1 then 
            if self.col1 == nil then 
                self.col1 = Drequire("game.SkyCity.Shop.SkyCityShopClubCellNode"):create(cc.size(305, 350))
            else
                self.col1:resetView(cc.size(305, 350))
            end
            self.ui.m_node1:addChild(self.col1)
            return self.col1
        end

        if index == 2 then 
            if self.col2 == nil then 
                self.col2 = Drequire("game.SkyCity.Shop.SkyCityShopClubCellNode"):create(cc.size(305, 350))
            else
                self.col2:resetView(cc.size(305, 350))
            end
            self.ui.m_node2:addChild(self.col2)
            return self.col2
        end
    end
end

return SkyCityShopClubCell