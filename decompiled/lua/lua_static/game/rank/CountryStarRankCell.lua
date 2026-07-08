
 local CountryStarRankCell = class("CountryStarRankCell",
	function() 
		return cc.Layer:create()
	end
)

function CountryStarRankCell:create(idx)
	local view = CountryStarRankCell.new()
	Drequire("game.rank.CountryStarRankCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function CountryStarRankCell:initView()
	self.ctrl = require("game.rank.CountryStarRankController").getInstance()
	
	return true
end

function CountryStarRankCell:onEnter( )

end

function CountryStarRankCell:onExit( )
	
end

function CountryStarRankCell:refreshCell(info, idx)
	-- dump(info, "CountryStarRankCell:refreshCell", 10)
	self.m_info = info
    self.m_index = idx
    self.m_type = info.type
    self.ui.m_headNode:removeAllChildren()

    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

    if(self.m_index==0) then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_numspr1:setVisible(true)
    elseif(self.m_index==1) then
        self.ui.m_sprBG2:setVisible(true)
        self.ui.m_numspr2:setVisible(true)
    elseif(self.m_index==2) then
        self.ui.m_sprBG3:setVisible(true)
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setVisible(true)
        self.ui.m_numText:setString(CC_ITOA(self.m_index+1))
    end

    self:setInfoByType()
end

function CountryStarRankCell:setInfoByType()
	if self.m_info.type == 1 then
		-- 背景条颜色
		if self.ctrl:isMyCountry(tonumber(self.m_info.serverId)) then
			self.ui.m_sprBG4:setVisible(true)
			self.ui.m_sprBG1:setVisible(false)
			self.ui.m_sprBG2:setVisible(false)
			self.ui.m_sprBG3:setVisible(false)
		else
			self.ui.m_sprBG4:setVisible(false)
		end

		-- 名字
		local kingdomName = self.m_info.name
		self.ui.m_text1:setString(kingdomName)
		local kingName = ""
		if self.m_info.kingName == "" then
			kingName = getLang("110025", getLang("110077"))
		else
			kingName = getLang("110025", self.m_info.kingName)
		end
		self.ui.m_text2:setString(kingName)
		
		-- 国旗
		local banner = self.m_info.banner
		if banner == nil or banner == "" then
			banner = "UN"
		end
		banner = banner .. ".png"
		local spr = CCLoadSprite:call("createSprite", banner)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
		self.ui.m_headNode:addChild(spr)

		-- 星级
		self.ui.m_nodeStar:setVisible(true)
		local param = {num = tonumber(self.m_info.star) or 0,scale = 0.45,parent = self.ui.m_nodeStar}
		Drequire("game.fortress.ExpeditionStarNode"):create(param)
	end 
end

return CountryStarRankCell