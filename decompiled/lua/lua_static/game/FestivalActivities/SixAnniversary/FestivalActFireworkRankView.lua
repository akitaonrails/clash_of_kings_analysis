--烟花排行榜
local FestivalActFireworkRankView = class("FestivalActFireworkRankView", function( )
	  return PopupBaseView:create()
end)


function FestivalActFireworkRankView:ctor(actId,ctl)
     Drequire("game.FestivalActivities.SixAnniversary.FestivalActFireworkRankView_ui"):create(self, 0)
	 self.controller = ctl or require("game.FestivalActivities.SixAnniversary.FestivalActFireworksCtr").getInstance()
	 self.actId = actId
end

function FestivalActFireworkRankView:create(actId,ctl)
	local view = FestivalActFireworkRankView.new(actId,ctl)
	if view:initNode() then return view end
end

function FestivalActFireworkRankView:initNode( )

	local para7 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para7")
	local str = string.split(para7,";")
	self.ui.m_lbDesc:setString(getLang(unpack(str)))
	local title = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para8")
	if title ~= "" then
		local titleData =  string.split(title,";")
		for i = 1, 4 do
			-- body
			self.ui["m_lb"..i]:setString(getLang(titleData[i] or ""))
		end
	
	end
	self.controller:reqRank(self.actId)
     return true
end

function FestivalActFireworkRankView:refreshUI( ... )

	self.ui:setTableViewDataSource("m_listTableView",  self.controller.rankData)
	
	self.ui.m_nodeMy:setVisible(self.controller.selfRank and self.controller.selfRank == 0)
	if self.controller.selfRank and self.controller.selfRank == 0 then
		local playerInfo = GlobalData:call("getPlayerInfo")
		if playerInfo then
			local uid = playerInfo:getProperty("uid")
			local allianceInfo = playerInfo:getProperty("allianceInfo")
            local pic = playerInfo:getProperty("pic")
			local picver =  tonumber(playerInfo:getProperty("picVer"))
			local name = playerInfo:getProperty("name")
			if allianceInfo then
				local allianceName = allianceInfo:getProperty("name")
				name = table.concat({"[",allianceName,"]",name})
			end
			self.ui.m_lbName:setString(name)
			self.ui.m_headIconNode:removeAllChildren()
			local sf = CCLoadSprite:call("getSF",pic..".png")
			local newpic = sf and pic..".png" or "g044.png"
			
			local icon = CCLoadSprite:call("createSprite",newpic)
			CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 48, true)
			self.ui.m_headIconNode:addChild(icon)

			local headImgNode = HFHeadImgNode:call("create")
			if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
				if headImgNode then
					headImgNode:call("initHeadImgUrl2", self.ui.m_headIconNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 48, true)
				end
			else
				
			end
		end
		self.ui.m_lbCount:setString(self.controller.count)
	end
	
end 


function FestivalActFireworkRankView:onClickClose( ... )
	
	PopupViewController:call("removePopupView", self)
end 

function FestivalActFireworkRankView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end


function FestivalActFireworkRankView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActFireworkRankView:onEnter( ... )
	-- body	
	registerScriptObserver(self, self.refreshUI, "FestivalActFireworksRank_refresh") 
end
function FestivalActFireworkRankView:onExit( ... )
	-- body
	unregisterScriptObserver(self, "FestivalActFireworksRank_refresh")
end


return FestivalActFireworkRankView