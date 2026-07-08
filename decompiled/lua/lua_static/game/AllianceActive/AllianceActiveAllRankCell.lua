
 local AllianceActiveAllRankCell = class("AllianceActiveAllRankCell",
	function() 
		return cc.Layer:create()
	end
)

function AllianceActiveAllRankCell:create(idx)
	local view = AllianceActiveAllRankCell.new()
	Drequire("game.AllianceActive.AllianceActiveAllRankCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceActiveAllRankCell:initView()
	self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	
	return true
end

function AllianceActiveAllRankCell:onEnter( )

end

function AllianceActiveAllRankCell:onExit( )
	
end

function AllianceActiveAllRankCell:refreshCell(info, idx)
	-- dump(info, "AllianceActiveAllRankCell:refreshCell", 10)
	self.m_info = info
    self.m_index = idx
    self.ui.m_headNode:removeAllChildren()

    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

	local sf = nil
    if(self.m_index==0) then
        self.ui.m_sprBG1:setVisible(true)
		self.ui.m_numspr1:setVisible(true)
		sf = CCLoadSprite:call('getSF', "common11baoxiangjin.png")
    elseif(self.m_index==1) then
        self.ui.m_sprBG2:setVisible(true)
		self.ui.m_numspr2:setVisible(true)
		sf = CCLoadSprite:call('getSF', "common11baoxianglan.png")
    elseif(self.m_index==2) then
        self.ui.m_sprBG3:setVisible(true)
		self.ui.m_numspr3:setVisible(true)
		sf = CCLoadSprite:call('getSF', "common11baoxianghui.png")
    else
        self.ui.m_numText:setVisible(true)
		self.ui.m_numText:setString(CC_ITOA(self.m_index+1))
		sf = CCLoadSprite:call('getSF', "common11baoxianghui.png")
	end
	
	self.ui.m_boxSpr:setSpriteFrame(sf)

    self:setInfo()
end

function AllianceActiveAllRankCell:setInfo()
	-- 背景条颜色
	if self.m_info.myRank == tonumber(self.m_info.rank) then -- 自己盟
		self.ui.m_sprBG4:setVisible(true)
		self.ui.m_sprBG1:setVisible(false)
		self.ui.m_sprBG2:setVisible(false)
		self.ui.m_sprBG3:setVisible(false)
	else
		self.ui.m_sprBG4:setVisible(false)
	end

	local icon = ""
	local a_tbl = utils.jsonDecode(self.m_info.info)
	icon = a_tbl.icon
	if icon == "" then
		icon = "Allance_flay"
	end

	-- 联盟旗帜
	local flag = AllianceFlagPar:call("create", icon .. ".png")
	flag = tolua.cast(flag, "cc.Node")
	flag:setScale(80/flag:getContentSize().width)
	self.ui.m_headNode:addChild(flag)

	-- 联盟盟名字
	local aliName = self.m_info.aliName or ""
	local abbr = a_tbl.abbr or aliName
	self.ui.m_text1:setString(string.format("(%s)%s(#%s)", abbr, aliName, self.m_info.sid))

	-- 盟主名字
	self.ui.m_text2:setString(self.m_info.leaderName or "")

	-- 联盟活跃度
	self.ui.m_text3:setString(self.m_info.score or "0")
end

function AllianceActiveAllRankCell:onRewardButtonClick()
	if self.m_info.callback and self.m_index then
		self.m_info.callback(tonumber(self.m_index+1))
	end
end

return AllianceActiveAllRankCell