

local SkyCityTypeTabCell = class("SkyCityTypeTabCell", cc.Layer)

function SkyCityTypeTabCell:create(typeid, name)
    local view = SkyCityTypeTabCell.new()
    Drequire("game.SkyCity.Bag.SkyCityTypeTabCell_ui"):create(view, 0)
	if view:initView(typeid, name) == false then
		return nil
	end
  	return view
end

function SkyCityTypeTabCell:initView(typeid, name)
    self.typeid = typeid
    self.ui.m_tabIcon:setDisplayFrame(CCLoadSprite:call('loadResource', "skycity_goods_type_"..typeid..".png"))
    self.ui.m_tabLabel:setString(getLang(name))
    return true
end

function SkyCityTypeTabCell:setActive(active)
    self.ui.m_btnSelect:setVisible(active)
end

function SkyCityTypeTabCell:onClickBtn()
    gNotifierCenter:trigger("SkyCityBagSwitchType",self.typeid)
end

return SkyCityTypeTabCell