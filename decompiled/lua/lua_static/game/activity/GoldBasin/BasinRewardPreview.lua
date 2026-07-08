-- @Author: tangwen
-- @Date:   2019-06-06 16:52:56
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-08 21:23:40

local BasinRewardPreview = class("BasinRewardPreview", cc.Layer)

function BasinRewardPreview:ctor()
end
   

function BasinRewardPreview:create(data)
    local view = BasinRewardPreview.new()
    Drequire("game.activity.GoldBasin.BasinRewardPreview_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function BasinRewardPreview:onEnter()

end

function BasinRewardPreview:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function BasinRewardPreview:onExit()
  
end

function BasinRewardPreview:initView(data)
	data = string.splitNSep(data,"|;")

	-- local test_str = "555;10"
	-- local test_split = string.splitNSep(test_str,"|;")
	-- dump(test_split,"test_split is ")

	
	local number_cfg = {
		interval_h = 50,
		scale = 2,
	}

	local desc_cfg = {
		interval_h = 60,
	}
	local node1 = self.ui.m_node1
	local node2 = self.ui.m_node2

	local off_x = -90
	--
	for i,v in ipairs(data) do
		local txt = self:_makeNumber(v[1])
		node1:addChild(txt)
		txt:setPositionY( -(i-1) * number_cfg.interval_h )

		local ty = -(i-1) * desc_cfg.interval_h

		local donw_node = cc.Node:create()
		node2:addChild(donw_node)
		donw_node:setPositionY( ty )

		local txt2 = self:_makeTxt(v[2])
		local txt3 = self:_makeNumber(v[1] .. ":")
		txt3:setScale(0.5)
		donw_node:addChild(txt3)
		donw_node:addChild(txt2)
		utils.getExtendClass( 'arrangeHorrizenCenter' ).create(donw_node)
	end


	local staticTextArr = {
		{self.ui.m_text1,"176892"},
		{self.ui.m_text2,"9710601"},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

    return true
end

function BasinRewardPreview:_makeNumber( num_str )
	local addLabel = cc.LabelBMFont:create(num_str, "pve_fnt_title.fnt")
    return addLabel
end

function BasinRewardPreview:_makeTxt( str_str )
	str_str = str_str .. "%"

	local tn2 = cc.LabelTTF:create(getLang( "176894",str_str ), "Helvetica", 20)
	local tw = math.min(tn2:getContentSize(  ).width,400)
	local str = "<s 18><c ffffffff>" .. getLang("176894","<s 20><c ffff0aff>"..str_str.."<s 18><c ffffffff>")

	local t_name = IFHyperlinkText:call("create",str,cc.size(tw,0),false,false)
	return t_name
end

return BasinRewardPreview