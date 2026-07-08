 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')


local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()


local ThemeGuideKingHeroTableCell = class("ThemeGuideKingHeroTableCell", cc.Layer) --积分,头像,名称等

local ThemeGuideKingDonateView = class("ThemeGuideKingDonateView", function( )
   return PopupBaseView:create()
end)


function ThemeGuideKingDonateView:create(index)
	local view = ThemeGuideKingDonateView.new()

	
	if view:initNode(index) then return view end
end

function  ThemeGuideKingDonateView:ctor(viewSize)

    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing2_face")
	Drequire("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingDonateView_ui"):create(self,3,viewSize)
end


function ThemeGuideKingDonateView:showAnimation(satrtNode,endNode)
    -- 动画
    local node = Utils.createParticle('petupgrade_lizituowei1')

    local sx = satrtNode:getPositionX()
    local sy = satrtNode:getPositionY()

    node:setPosition(ccp(sx,sy))
    self.ui.m_pLayerMain:addChild(node)
    local beziercofig = {}
    -- end
    local endx = endNode:getPositionX()
    local endy = endNode:getPositionY()
	beziercofig[3] = cc.p(endx,endy)
    --cc.p(endx,endy)
    -- control
    beziercofig[1] = cc.p(sx, sy)
    beziercofig[2] = beziercofig[1]
    local forward = cc.BezierTo:create(1, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    node:runAction(cc.Sequence:create(cc.DelayTime:create(0.8),forward, cc.CallFunc:create(function ()
        endNode:removeAllChildren()
       local particle = Utils.createParticle('petupgrade_lizituowei2')
       endNode:addChild(particle)
    end), cc.RemoveSelf:create()))
end

function ThemeGuideKingDonateView:initNode(index) 

 
	
	self.heroIds =  ThemeGuideKingCtl:getHeroId()
    self.heroData = ThemeGuideKingCtl:getChoiceData()
    self.viewItems = ThemeGuideKingCtl:getDonateItems()
    self.selectId = 1
	self:setTitleName(getLang("684593"))
     
   
    --ButtonSmoker:setText(self.ui.m_btn2, "684609")

    self:createPageView(#self.heroIds,index)

    self:updateHelpTable()

    self:updateViewIcon()

   -- self:setUpdateFinshTime()
	return true
	
end


function ThemeGuideKingDonateView:setUpdateFinshTime()

    self.endTime =ThemeGuideKingCtl:GetNextDayZeroTimestamp(getTimeStamp())
	if not self.v_scheduleId and self.endTime > getTimeStamp() then
        local  scheduler = self:getScheduler()
		 self.v_scheduleId = scheduler:scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	 end
     
end 

function ThemeGuideKingDonateView:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbMyScore:setString(getLang('684616').. CC_SECTOA(self.m_leftTime))
	end
	if self.m_leftTime <= 0 then
			local now = getTimeStamp()
			
			if  now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
			else -- 未开始或者没有数据
	            self:closeSchedule()
                self.ui.m_lbMyScore:setString(getLang("4249604"))
			end
	end
end
function ThemeGuideKingDonateView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function ThemeGuideKingDonateView:registerTouch(  )
 local function touchHandle(eventType, x, y)
	 if eventType == "began" then
	   return self:onTouchBegan(x, y)
	 end
  end
  self.ui.m_layerPageIcon:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
  self.ui.m_layerPageIcon:registerScriptTouchHandler(touchHandle)
  self.ui.m_layerPageIcon:setTouchEnabled(true)
  self.ui.m_layerPageIcon:setSwallowsTouches(true)
end
function ThemeGuideKingDonateView:onTouchBegan( x,y )


end


function ThemeGuideKingDonateView:updateHelpTable()
	-- body

	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_pNodeList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_pNodeList:addChild(self.m_tableView)
end


function ThemeGuideKingDonateView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.viewItems then return end
    
    local cell = tab:dequeueGrid()
    local itemData = self.viewItems[luaIdx]

    if not cell then 
        cell = Drequire("game.ThemeGuide.ThemeGuideKing.TGKDonateItemCell"):create(self.ui.m_pNodeList) 
        local function setSelect(index)
            -- body
            if (index) == self.selectId then
                -- body
                return 
            end
            local cell =  self.m_tableView:getGrideAtIndex(self.selectId - 1)
            if cell then
                -- body
                cell:updateSelect(false) 
            end
            self.selectId = index
            self:updateViewIcon()
        end
        cell:setSelectFun(setSelect)
    else 
        cell:updateByData(itemData)
    end

   
    cell:refreshCell(itemData,luaIdx,self.selectId == luaIdx)
	
	return cell
end

function ThemeGuideKingDonateView:numberOfCellsInTableView()
    return math.ceil(#self.viewItems / 6)
end

function ThemeGuideKingDonateView:numberOfGridsInCell()
    return 6
end

function ThemeGuideKingDonateView:gridSizeForTable()
    return 90, 90
end



function ThemeGuideKingDonateView:getSpriteForName(name)
     
	local picFrame = CCLoadSprite:call("getSF", name..".png")
    local sprite =  cc.Sprite:createWithSpriteFrame(picFrame)

    return   sprite or nil
end 
function ThemeGuideKingDonateView:createPageView(cellnum,heroIndex)

    if self.m_tablePageView then
		self.m_tablePageView:removeFromParent()
		self.m_tablePageView = nil
	end
    self.m_cellCount = cellnum


	
	self.ui.m_pNodeHero:removeAllChildren()
	self.stageCells = {}
    -- 使用pageview
    local function createFunc(index)
       
        local key =  self.heroIds[index + 1]
		local cell =  ThemeGuideKingHeroTableCell:create(self.heroData[key].pic)
        
		table.insert(self.stageCells, cell)
		return cell
	end
    
	 
    local function refreshFunc(cell, index)
	
        local key =  self.heroIds[index + 1]
        cell:updateHeroImg(self.heroData[key].pic)
       
	end

    local function cellMoveEvent(cell, index)

		
	   self:refreshUI(index + 1)
	end
    
	local function touchMoveStar()
		-- body
	end

    self.m_tableViewSize = self.ui.m_pNodeHero:getContentSize()

    self.m_tablePageView = Drequire("game.utility.TableViewPage").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		touchMoveStar = touchMoveStar,
		cellNum       =  self.m_cellCount,
		cellSize      = self.m_tableViewSize,
	})

    self.ui.m_pNodeHero:addChild(self.m_tablePageView)
	self.m_tablePageView:setPosition(ccp(0,0))

	self:moveCellToIndex(heroIndex)
end

function ThemeGuideKingDonateView:updateViewIcon()
    -- body
    local  itemData = self.viewItems[self.selectId]
    
    self.ui.m_iconSpNode:removeAllChildren()
   
    local  m_itemId =  tonumber(itemData.itemId) 
    local toolInfo = ToolController:call("getToolInfoForLua", m_itemId)
		if toolInfo then
			local count = toolInfo:call("getCNT")
			-- self.m_count = count
			-- self.m_numLabel:setString(tostring(count))
			local name = CCCommonUtilsForLua:call("getNameById", tostring(m_itemId))
            local key =  self.heroIds[self.m_curIndex]
            local buffer =  (key == ThemeGuideKingCtl.npcId) and ThemeGuideKingCtl:getNpcBuff(ThemeGuideKingCtl.npcId)/100 or nil
            
            local text = name .."  ("..getLang("684612", itemData.num) ..")"

            if buffer then
                -- body
                text = name .."  ("..getLang("684612", itemData.num.."+".. itemData.num * buffer) ..")"

            end
			self.ui.itemName:setString(text)
			local desc = CCCommonUtilsForLua:call("getPropById", tostring(m_itemId), "description")
			self.ui.itemDes:setString(getLang(desc))
            self.ui.itemDes:setAnchorPoint(cc.p(0.0,1))
            self.ui.itemDes:setPositionY(70)
            if count > 0 then
                -- body
                self.ui.m_marchBtn:setEnabled(true)
            else 
                self.ui.m_marchBtn:setEnabled(false)
            end
            self.ui.m_pLabelTTF9:setString(getLang("684612", itemData.num))
            CCCommonUtilsForLua:call("createGoodsIcon", m_itemId , self.ui.m_iconSpNode, CCSize(72, 72))
		end
end


function ThemeGuideKingDonateView:refreshUI(curPage) --
     
    curPage = curPage or self.m_curIndex
	self.m_curIndex = curPage 

    local key =  self.heroIds[self.m_curIndex]
    self.ui.m_pMarquee13:setString(getLang(self.heroData[key].name))
    
  
    self.ui.m_pScale9Bg:setVisible((key == ThemeGuideKingCtl.npcId))
   
    self.ui.m_arrowLeftSpr:setVisible(not (self.m_curIndex == 1) )

    self.ui.m_arrowRightSpr:setVisible(not (self.m_curIndex ==  #self.heroIds) )

    self:updateViewIcon()
end

function ThemeGuideKingDonateView:updateRedEnvelopes(tbl)

    
	local  isEnabled = (tbl.hasSign ~= nil) and  (tbl.hasSign == "0") --未打卡

	self.ui.m_pRedEnvelopes:setEnabled(isEnabled) --需要一个不可点击的图片
	
	
end


function ThemeGuideKingDonateView:onTalkView() --去积分界面
    
    local timesMax = tonumber(ThemeGuideKingCtl:getChatTimes()) 
    local curTimes = tonumber(ThemeGuideKingCtl.currentChatNum)
    
    local dsTimes  = (timesMax - curTimes) < 0 and 0 or (timesMax - curTimes)

    if dsTimes == 0 then
        
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("684620"))
        return 
    end 
    local key =  self.heroIds[self.m_curIndex]
    ThemeGuideKingCtl:openViewByName(1,ThemeGuideKingCtl.LayerName.ThemeGuideKingDialogueView,key)
    
end 

function ThemeGuideKingDonateView:onRank() --去排行榜
	ThemeGuideKingCtl:openViewByName(1,ThemeGuideKingCtl.LayerName.ThemeGuideRankView)
end 

function ThemeGuideKingDonateView:updateDayProgress()
	local data = self.controller:getData(self.actId)
   
	if data and #data > 0 then 
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
			view:scrollToFirstCanRewardNode()
		end
	end
end 
function ThemeGuideKingDonateView:updateAcceptboxreward()
   
    local _precessData = ThemeGuideKingCtl:getProgressData()
    if _precessData and #(_precessData) > 0 then
        local _view = Drequire("game.CommonPopup.CommonProgressView").create(_precessData, 580)
        if _view then
            self.ui.m_nodeProgress:removeAllChildren()
            self.ui.m_nodeProgress:addChild(_view)
        end
    end
    
    local timesMax = tonumber(ThemeGuideKingCtl:getChatTimes()) 
    local curTimes = tonumber(ThemeGuideKingCtl.currentChatNum)
    
    local dsTimes  = (timesMax - curTimes) < 0 and 0 or (timesMax - curTimes)
    self.ui.m_pLabelTalkNums:setString(dsTimes.."/"..timesMax)
  --
   -- self.ui.m_pControlButton16:setEnabled(dsTimes~=0)

    self.ui.m_lbProTitle:setString(getLang("684615",ThemeGuideKingCtl.m_curData.process or 0))
    self.ui.m_pSpriteRed:setVisible(dsTimes~=0)

    if ThemeGuideKingCtl.npcId ~= "" then
        self.ui.m_pLabelBack:setString(getLang("684610",ThemeGuideKingCtl:getNpcBuff(ThemeGuideKingCtl.npcId).."%"))

        local key =  self.heroIds[self.m_curIndex]
        self.ui.m_pScale9Bg:setVisible((key == ThemeGuideKingCtl.npcId))
    end
end


function ThemeGuideKingDonateView:updateScoreAction() --飞动画

    self:updateAcceptboxreward() 
    
    self.m_tableView:reloadData()
    self:showAnimation(self.ui.m_pNodeStart,self.ui.m_pNodeEnd1)
    self:showAnimation(self.ui.m_pNodeStart,self.ui.m_pNodeEnd2)

   
  
end 
function ThemeGuideKingDonateView:onEnter( )

   
	self:setTitleName(getLang(ThemeGuideKingCtl:getActityName()))
   
    self:setUpdateFinshTime()
    ThemeGuideKingCtl:requestTGKDonationview()
    --msg_TGKDonation
  
	gNotifierCenter:listen("msg_updateAcceptboxreward", self.updateAcceptboxreward, self) -- 矿点解锁动画 
    gNotifierCenter:listen("msg_TGKDonation", self.updateScoreAction, self) -- 矿点解锁动画 
 
end

function ThemeGuideKingDonateView:onExit( )
    --刷新总入口icon小红点
       self:closeSchedule()
       gNotifierCenter:ignore("msg_updateAcceptboxreward", self.updateAcceptboxreward, self)
       gNotifierCenter:ignore("msg_TGKDonation", self.updateScoreAction, self)
       
   end

function ThemeGuideKingDonateView:moveCellToIndex(index)
	--self:refresh()
	if self.m_tablePageView then
	
	  self.m_tablePageView:moveNextCell(index - 1, true)
		
	end
end


function ThemeGuideKingDonateView:onBtnRight()
	local curPage = math.min(self.m_curIndex + 1,#self.heroIds)
	--self:refreshUI(curPage)
	self:moveCellToIndex(curPage, true)
	
end
function ThemeGuideKingDonateView:onBtnLeft()
	local curPage = math.max(self.m_curIndex - 1,1)
	self:moveCellToIndex(curPage, true)
end



function ThemeGuideKingDonateView:onCleanup()

 
end

function ThemeGuideKingDonateView:onClickAssistance()
    
    if ThemeGuideKingCtl:isTimeOver() then
        -- body
        self.ui.m_marchBtn:setEnabled(false)
        return 
    end 
    
    local  itemData = self.viewItems[self.selectId]

    local  m_itemId =  tonumber(itemData.itemId) 
    local toolInfo = ToolController:call("getToolInfoForLua", m_itemId)
    local count  =  0
    if toolInfo then
         count = toolInfo:call("getCNT")
         Dprint("count = ",count)
    end

    local  data = {}
    data.itemId = tonumber(itemData.itemId) 
    data.minNum = 1
    data.maxNum = count
    data.content = "684614"
    data.contentNum =  tonumber(itemData.num)
    data.content1 = "684624;".."1"
    data.btn1Name = getLang("684613").."x"..data.maxNum
    data.btn2Name = getLang("684611")
    data.sureContent = "52571056"

    --加成 
    local key =  self.heroIds[self.m_curIndex]
    data.buffer =  (key == ThemeGuideKingCtl.npcId) and ThemeGuideKingCtl:getNpcBuff(ThemeGuideKingCtl.npcId)/100 or nil

    data.okCallBack = function (num)
        local itemStr =  m_itemId..";"..num
       -- self.controller:sendDHBossDonation(itemStr)

       local key =  self.heroIds[self.m_curIndex]
       ThemeGuideKingCtl:requestTGKDonation(itemStr,key)

        local curView = PopupViewController:call("getCurrentPopupView")  
        PopupViewController:call("removePopupView", curView)
        
    end
   

    data.onClickBtnMax = function (num)
        local itemStr =  m_itemId..";"..num

        local key =  self.heroIds[self.m_curIndex]
        ThemeGuideKingCtl:requestTGKDonation(itemStr,key)
        local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)
        
    end
    
    local view = Drequire("game.EastRoad.DonateItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)    

end

function ThemeGuideKingHeroTableCell:create(pic)
	local view = ThemeGuideKingHeroTableCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideKingHeroTableCell.ccbi",0,nil,true,{})
	if view:initNode(pic) then return view end
end

function ThemeGuideKingHeroTableCell:initNode(pic)
	
    local picFrame = CCLoadSprite:call("getSF", pic..".png")
    self.ui.m_pSprite:setSpriteFrame(picFrame)
	return true
end


function ThemeGuideKingHeroTableCell:updateHeroImg(pic)

    local picFrame = CCLoadSprite:call("getSF", pic..".png")
    self.ui.m_pSprite:setSpriteFrame(picFrame)
end 

return ThemeGuideKingDonateView
