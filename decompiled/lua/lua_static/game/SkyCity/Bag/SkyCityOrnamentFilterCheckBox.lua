

local SkyCityOrnamentFilterCheckBox = class("SkyCityOrnamentFilterCheckBox", cc.Node)

function SkyCityOrnamentFilterCheckBox:create(key, data, label)
    local view = SkyCityOrnamentFilterCheckBox.new()
    Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterCheckBox_ui"):create(view, 0)
	if view:initView(key, data, label) == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentFilterCheckBox:initView(key, data, label)
    self.ui.m_lLabel1:setString(getLang(label))
    self.data = data
    self.key = key
    self.ui.m_lSelectSprite1:setVisible( self.data[self.key] )
    return true
end

function SkyCityOrnamentFilterCheckBox:onLButtonClick()
    if self.isRadio then --单选模式
        if self.data[self.key] == true then return end
        self.data[self.key] = true
        self.ui.m_lSelectSprite1:setVisible( self.data[self.key] )
        if self.group ~= nil and self.group.nodes ~= nil then
            for _, v in pairs(self.group.nodes) do
                if v.key ~= self.key then 
                    v:setValue(false)
                end
            end
        end
        return
    end

    self.data[self.key] = not self.data[self.key]
    self.ui.m_lSelectSprite1:setVisible( self.data[self.key] )
end

function SkyCityOrnamentFilterCheckBox:setValue(value)
    self.data[self.key] = value
    self.ui.m_lSelectSprite1:setVisible( self.data[self.key] )
end

return SkyCityOrnamentFilterCheckBox