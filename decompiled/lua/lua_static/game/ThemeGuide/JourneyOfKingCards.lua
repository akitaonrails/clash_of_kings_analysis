--主题导航 列王之旅卡集
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local JourneyOfKingCards = class("JourneyOfKingCards", function( )
	  return PopupBaseView:create()
end)



function  JourneyOfKingCards:ctor()
   self.ctrl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
end

function JourneyOfKingCards:create(configs,title)
	local view = JourneyOfKingCards.new()
    utils.getExtendClass( "Template_ui" ):create(view,"JourneyOfKingCards.ccbi",0,nil,true,
	{"onBtnRight","onBtnLeft","onClickBtnTip","onClickCollectBtn","onClickBtnReplay"})
	if view:initNode(configs,title) then return view end
end

function JourneyOfKingCards:initNode(configs,title) 

--	self:createPicScrollView()
	self:setTitleName(getLang(title))
	self.curPage = 0
	self.configs = configs
	self.m_curIndex = 0
	self.actionSign = {}
	self:createPageView(#self.configs)
	return true
end

function JourneyOfKingCards:createPageView(cellnum)

    if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end
    self.m_cellCount = cellnum


	
	self.ui.m_nodeScroll:removeAllChildren()
	self.stageCells = {}
    -- 使用pageview
    local function createFunc(index)
		local cell = Drequire("game.ThemeGuide.JourneyOfKingCardPage"):create(self.configs[index+1])
		table.insert(self.stageCells, cell)
		return cell
	end
    
	 
    local function refreshFunc(cell, index)
		Dprint("@@@index = ",index)
		cell:refreshUI(self.configs[index+1])
	end

    local function cellMoveEvent(cell, index)

		self:updateVisible(true)
	   self:refreshUI(index + 1)
	end
    
	local function touchMoveStar()
		-- body
		Dprint("@@@touchMoveStar")
		self:updateVisible(false)
	end

    self.m_tableViewSize = self.ui.m_nodeScroll:getContentSize()

    self.m_tableView = Drequire("game.utility.TableViewPage").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		touchMoveStar = touchMoveStar,
		cellNum       =  self.m_cellCount,
		cellSize      = self.m_tableViewSize,
	})

    self.ui.m_nodeScroll:addChild(self.m_tableView)
	self.m_tableView:setPosition(ccp(0,0))

	--self:moveCellToIndex(1)
end

function JourneyOfKingCards:updateVisible(flag)
	-- body
	self.ui.m_btnCollect:setVisible(flag)
	self.ui.m_btnReplay:setVisible(flag)
	self.ui.m_btnTip:setVisible(flag)
	
end
function JourneyOfKingCards:moveCellToIndex(index, showAciton)
	--self:refresh()
	if self.m_tableView then
		self:updateVisible(false)
		if showAciton and showAciton == true then
			self.m_tableView:moveNextCell(index - 1, false)
		else
			self.m_tableView:moveNextCell(index - 1, true)
		end
	end
end

function JourneyOfKingCards:refreshUI(curPage)

	if self.m_curIndex == curPage  then
		return
	end

	
	curPage = curPage or self.m_curIndex
	self.m_curIndex = curPage 

	local pageNum = #self.configs 
	self.ui.m_arrowRightSpr:setVisible(curPage < pageNum)
	self.ui.m_arrowLeftSpr:setVisible(curPage > 1)
	
	local config = self.configs[curPage]
	self.ui.m_sprCard:setVisible(not config.journey_card_pic)
	self.ui.m_btnReplay:setVisible(false)
	local spine = string.split(config.spine,"|")
	if self.stageCells[self.m_curIndex] and (not self.actionSign[self.m_curIndex]) then
		-- body
		self.stageCells[self.m_curIndex]:setPlayAni({spineGuideID = spine[2]})
		self.actionSign[self.m_curIndex] = true
	end

	   
		--是否展示重播按钮
    self.ui.m_btnReplay:setVisible(spine[1] and spine[1] ~= "")
		--是否能播放重放
	local subconfig = ThemeGuideCtl:getSubConfigById(config.unlock_para)
	self.ui.m_btnReplay:setEnabled(ThemeGuideCtl:getConfigState(subconfig) > 0)

	-- self.curPage = curPage
	-- --是否获得，是否喜欢状态
	--  local zhuxianSign = ThemeGuideCtl:getZhuxianSign()
	--  local isGet= zhuxianSign[config.unlock_para]
	--  self.ui.m_lbState:setString(isGet and getLang("152214")or getLang("150299"))
	 local cardsCollect = ThemeGuideCtl:getCardsCollect()
	 self.ui.m_btnCollect:setEnabled(not cardsCollect[config.id])
	 local  pngName = (not cardsCollect[config.id]) and "ThemeGuide_xin_gray.png" or "ThemeGuide_xin.png"
	 self:updateButton(self.ui.m_btnCollect,pngName)
	--  self.ui.m_lbName:setString(getLang(config.journey_name))
end
function JourneyOfKingCards:onBtnRight()
	local curPage = math.min(self.m_curIndex + 1,#self.configs)
	--self:refreshUI(curPage)
	self:moveCellToIndex(curPage, true)
	
end
function JourneyOfKingCards:onBtnLeft()
	local curPage = math.max(self.m_curIndex - 1,1)
	self:moveCellToIndex(curPage, true)
end

function JourneyOfKingCards:onClickBtnTip()
   
	local config = self.configs[self.m_curIndex]
	local view = Drequire("game.ThemeGuide.ThemeGuideZhuxianSign"):create(config)
    PopupViewController:addPopupView(view)
end
function JourneyOfKingCards:onClickCollectBtn()
    
	local config = self.configs[self.m_curIndex]
	local cardsCollect = ThemeGuideCtl:getCardsCollect()
	if not cardsCollect[config.id] then
		-- body
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("684117"))
     
		--设置按钮变化
		ThemeGuideCtl:reqCollect(config.id)
	    LogController:postEventLog("BI_DUN_HUANG_CLICK_LIKE", {id = config.id})

		self:updateButton(self.ui.m_btnCollect,"ThemeGuide_xin.png")
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("684117"))
		-- body
		-- self:updateButton(self.ui.m_btnCollect,"ThemeGuide_xin_gray.png")
	end
	
end
function JourneyOfKingCards:updateButton(button,pngName)
    
   local 	frame = CCLoadSprite:call('getSF', pngName)
    if frame then
		button:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        button:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        button:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
	end
end 
function JourneyOfKingCards:onClickBtnReplay()

	Dprint("onClickBtnReplay self.m_curIndex",self.m_curIndex)



	 local  cell =   self.m_tableView:getTableView():cellAtIndex(self.m_curIndex-1)

	 if not cell  then
		-- body
		return 
	 end
    local function confirm()
		self.ui.m_btnReplay:setEnabled(false)
		self:setIconVisible(false)
		self.m_tableView:setTableTouchEnabled(false)
		local config = self.configs[self.m_curIndex]
		local spine = string.split(config.spine,"|")
		cell:setPlayAni({startGuideID = spine[1],endCallBack=function ()
			self:setIconVisible(true)
			self.m_tableView:setTableTouchEnabled(true)
			self.ui.m_btnReplay:setEnabled(true)
		end})
	end
	
	YesNoDialog:call("showYesNoFun",getLang("684216"),cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
end
function JourneyOfKingCards:setIconVisible(is)
	self.ui.m_nodeUI:setVisible(is)
end
function JourneyOfKingCards:onEnter( )
	ThemeGuideCtl:getEvent('msg_themeGuideCtl_collect'):add(self.refreshUI,self)
	
end
function JourneyOfKingCards:onExit( )
	ThemeGuideCtl:getEvent('msg_themeGuideCtl_collect'):remove(self.refreshUI,self)
end
return JourneyOfKingCards