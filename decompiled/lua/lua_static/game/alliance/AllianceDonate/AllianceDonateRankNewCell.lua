
 local AllianceDonateRankNewCell = class("AllianceDonateRankNewCell",
	function() 
		return cc.Layer:create()
	end
)

function AllianceDonateRankNewCell:create(idx)
	local view = AllianceDonateRankNewCell.new()
	Drequire("game.alliance.AllianceDonate.AllianceDonateRankNewCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function AllianceDonateRankNewCell:initView()
	self.ctrl = require("game.alliance.AllianceDonate.AllianceDonateRankNewController").getInstance()
	
	return true
end

function AllianceDonateRankNewCell:onEnter( )

end

function AllianceDonateRankNewCell:onExit( )
	
end

function AllianceDonateRankNewCell:refreshCell(info, idx)
	-- dump(info, "AllianceDonateRankNewCell:refreshCell", 10)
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
	self.ui.m_nodePerson:setVisible(false)
	self.ui.m_nodeAlliance:setVisible(false)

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

    self:setInfoByMainTab()
end

function AllianceDonateRankNewCell:setInfoByMainTab()
	if self.m_info.mainTab == 1 then -- 联盟
		self.ui.m_nodeAlliance:setVisible(true)
		local name = string.format("(%s)%s(#%s)", self.m_info.abbr, self.m_info.abbrename, self.m_info.sid)
		name = name .. "\n" .. self.m_info.name
		self.ui.m_lblAlliance1:setString(name)
		self.ui.m_lblAlliance2:setString(self.m_info.score or "0")

		local flag = AllianceFlagPar:call("create", self.m_info.icon .. ".png")
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(75/flag:getContentSize().width)
		self.ui.m_nodeFlag:addChild(flag)	
	elseif self.m_info.mainTab == 2 then -- 成员
		self.ui.m_nodePerson:setVisible(true)
		--头像
		self.ui.m_headNode:removeAllChildren()
		local pic = self.m_info.pic
		if not pic or pic == "0" then
			pic = "g044.png"
		else
			pic = pic .. ".png"
		end
		local head = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:call("setSpriteMaxSize", head, 65, true)   
		self.ui.m_headNode:addChild(head)
		local picVer = atoi(self.m_info.picVer)
		local uid = self.m_info.uid
		local m_headImgNode = HFHeadImgNode:call("create")
		if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
			local node = self.ui.m_headNode
			m_headImgNode:call(
				"initHeadImgUrl2",
				node,
				CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
				1.0,
				65,
				true
			)
		end
		self.ui.m_lblPerson1:setString(self.m_info.name)
		self.ui.m_lblPerson2:setString(self.m_info.donation or "0")
		
		if self.m_info.alliance_honor_long then
			self.ui.m_lblPerson3:setString(self.m_info.alliance_honor_long)
		else
			self.ui.m_lblPerson3:setString(self.m_info.alliance_honor or "0")
		end

		local rankstr = string.format("Alliance_R%s.png", self.m_info.rank)
		local rankpic = CCLoadSprite:call("createSprite", rankstr)
		self.ui.m_rankNode:addChild(rankpic)
		CCCommonUtilsForLua:call("setSpriteMaxSize", rankpic, 40, true)   
	end 
end

return AllianceDonateRankNewCell