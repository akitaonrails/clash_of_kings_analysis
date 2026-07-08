--盲盒活动 主界面
local BlindBoxRankView = class("BlindBoxRankView", function( )
	  return PopupBaseView:create()
end)

function  BlindBoxRankView:ctor()
   self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
   self.curTag = 1
   self.rankKey = {"MysteryBoxesSyncRank","MysteryBoxesSpecialSyncRank"}
   self.descDialog = {"9461763","9461767"}
end

function BlindBoxRankView:create()
	local view = BlindBoxRankView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "NCPetAtlas_face")
	Drequire("game.activity.BlindBox.BlindBoxRankView_ui"):create(view, 0)
    if view:initNode() then return view end
end

function BlindBoxRankView:initNode( )
	for i=1,2 do
		self.ctrl:requestRankInfo(self.rankKey[i],PlayerInfoController:getUid(),"group")
	end
	self.ui.m_btn1:setEnabled(false)
	local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
	tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
   
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(tab, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
	
    return true
end
function BlindBoxRankView:tableCellAtIndex(view, idx)
	local cell = view:dequeueCell()
	if nil == cell then
		cell = Drequire("game.activity.BlindBox.BlindBoxRankCell"):create()
	end
	local rankKey = self.rankKey[self.curTag]
	local data = self.ctrl.rankData[rankKey]
	if not data then return cell end
    cell:refreshCell(data.rankList[idx+1],idx,self.curTag == 2, self.m_theme)
	return cell
    
end

function BlindBoxRankView:refreshUI()
	self:setRankTitle()
	local rankKey = self.rankKey[self.curTag]
	local data = self.ctrl.rankData[rankKey]
	if not data then return end
    --刷新排行榜标题
	self.ui.m_lbDesc:setString(getLang( self.descDialog[self.curTag],data.num))
	self.ui:setTableViewDataSource("m_listTableView",data.rankList)

end

function BlindBoxRankView:onEnter( )
	self:setTitleName(getLang("108100"))
	registerScriptObserver(self, self.refreshUI, "BlindBox_rank")
end
function BlindBoxRankView:onExit( )
    unregisterScriptObserver(self, "BlindBox_rank")
end
function  BlindBoxRankView:onClickBtn(pSender, event)
    local tag = pSender:getTag()
	if tag < 1 or tag > 2 then return end
	if self.curTag == tag then return end
    self.curTag = tag
	for i=1,2 do
		self.ui["m_btn"..i]:setEnabled(i ~= self.curTag)
	end
	
	self:refreshUI()
end
function BlindBoxRankView:setRankTitle()
	 --排行榜标题位置
	self.ui.m_lb4:setVisible(self.curTag == 2)
	local first = 270
	local num = self.curTag == 2 and 3 or 2
	local tap = (640 - first)/num
	for i=2,4 do
		self.ui["m_lb"..i]:setPositionX(first + tap/2 + tap* (i-2))
	end
end
function BlindBoxRankView:onClickHelp()
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52237452"),{title = getLang("52237451")})
	PopupViewController:addPopupView(view)
	
end

function BlindBoxRankView:createWithTheme(theme)
	local view = BlindBoxRankView.new()
	Drequire("game.activity.BlindBox.BlindBoxRankView_ui"):create(view, 0)
    if view:initNodeWithTheme(theme) then return view end
end
function BlindBoxRankView:initNodeWithTheme(theme, type,resultData)
    self.m_theme = theme
    self:setStyle(theme)
    self:initNode()
    return true
end
function BlindBoxRankView:setStyle(theme)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_bg_"..theme..".png")
	if not frame  then
		return
	end
	self.ui.m_spBg:setVisible(true)
	for i=1,6 do
		self.ui["m_bg"..i]:setVisible(false)
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_bg_"..theme..".png"))
	self.ui.m_spIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_icon_"..theme..".png"))
	-- for i=1,2 do
	-- 	self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..theme..".png"))
	-- end
end
return BlindBoxRankView
