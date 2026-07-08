--盲盒 单开界面
local BlindBoxOpenView = class("BlindBoxOpenView", function( )
	  return PopupBaseView:create()
end)
local SCROLL_MOVE = 6
local UI_STATE = {
    IDLE = 1,--单开
    SELECT = 2,--选择 竞猜开盒 ,直接开盒子
    GUESS = 3--竞猜开盒
}
local oneItemWidth = 150

function  BlindBoxOpenView:ctor()
	self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    self.state = UI_STATE.IDLE
end

function BlindBoxOpenView:create(index)
	local view = BlindBoxOpenView.new()
	Drequire("game.activity.BlindBox.BlindBoxOpenView_ui"):create(view, 0)
    if view:initNode(index) then return view end
end

function BlindBoxOpenView:initNode(index )
    self.index = index
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.ctrl.costItemId, "icon")
    self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("getSF",  pic..".png") )
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 50, true)
    self.ui.m_lbItem:setString("x"..self.ctrl.costNum)
    local data = {}
    for i,v in ipairs(self.ctrl.commonPool) do
        local info = {isCard = true,rewardId = v.rewardId}
        table.insert(data,info)
    end
    self.ui:setTableViewDataSource("m_listTableView",data)
    self.allData = data
   
    --隐藏外显
    self.ui.m_lb2:setVisible(not table.isNilOrEmpty(self.ctrl.specialPool))
    if not table.isNilOrEmpty(self.ctrl.specialPool) then 
        local item = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
        item:refreshCell(self.ctrl.specialPool[1])
        item:setAnchorPoint(ccp(0.5,0.5))
        self.ui.m_nodeSpecial:addChild(item)
        table.insert( self.allData,{isCard = true,rewardId = self.ctrl.specialPool[1].rewardId})
    end
    return true
end

function BlindBoxOpenView:refreshUI(ref)
    local boxData =  self.ctrl.boxData[self.index]
    self.ui.m_nodeUI:setVisible(self.state == UI_STATE.IDLE)
    self.ui.m_nodeSelect:setVisible(self.state == UI_STATE.SELECT)
    self.ui.m_nodeGuess:setVisible(self.state == UI_STATE.GUESS)
    self.ui.m_nodeBtnOpen:setVisible(self.state ~= UI_STATE.IDLE)
    --local shaiziY = self.state == UI_STATE.IDLE and -373 or -550
    --self.ui.m_nodeShaizi:setPositionY(shaiziY)
    self.ui.m_nodeShaizi:setVisible(self.state == UI_STATE.IDLE)
    self.ui.m_aniBox:setVisible(self.state ~= UI_STATE.IDLE)
    self.ui.m_aniListview:setVisible(self.state ~= UI_STATE.IDLE)
    if self.state ~= UI_STATE.IDLE then
        self:setAni("box_idle")
    end
    
   
    if self.state == UI_STATE.SELECT then
       --设置气泡
	    self.ctrl:setQipao(self.ui.m_lbText,self.ui.m_qipaoSpr,getLang("9461791"))
        self.ui.m_btnShare:setEnabled(boxData.leftShareNum > 0)
    elseif self.state == UI_STATE.GUESS then
        --竞猜结束倒计时
        if not self.entry then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                if not tolua.isnull(self) then
                    self:updateTime(dt)
                end
                 end, 1, false))
            self:updateTime(0)
        end
        --竞猜人数
        local guessNum = 0
        if ref then
            local data =  dictToLuaTable(ref)
            guessNum = data.quizNum
        end
        self.ui.m_lbGuessNum:setString(getLang("9461754",guessNum))
       
    end
end
---活动倒计时
function BlindBoxOpenView:updateTime(dt)
    local boxData =  self.ctrl.boxData[self.index]
	if not boxData.quizEndTIme then return end
	 local leftTime =  boxData.quizEndTIme -  getTimeStamp()
	if leftTime > 0 then
		self.ui.m_lbTime:setString( getLang("9461753",CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString( getLang("9461753",CC_SECTOA(0)))
    end
	
end
function BlindBoxOpenView:onClickOpen()
    self.state = UI_STATE.SELECT 
    self:refreshUI()
end
--立刻开启
function BlindBoxOpenView:onClickNowOpen()
    if not self.ctrl:isItemEnough(self.ctrl.costNum) then return end
  
    self.ui.m_btnNowOpen:setEnabled(false)
    self.ctrl:reqOpen(BOX_OPEN_TYPE.ONE,self.ctrl.boxData[self.index].boxId,function (tbl)
        self.ui.m_btnNowOpen:setEnabled(true)
        PopupViewController:call("goBackPopupView")
        --弹结果
        local view = nil
        if self.m_theme then
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):createWithTheme(self.m_theme, BOX_OPEN_TYPE.ONE,tbl )
        else
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):create(BOX_OPEN_TYPE.ONE,tbl )
        end
        PopupViewController:addPopupView(view)
    end)
  
end
function BlindBoxOpenView:onClickShare()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end
    self.ui.m_btnShare:setEnabled(false)
    self.ctrl:reqShare(  self.ctrl.boxData[self.index].boxId,function ()
        self.ui.m_btnShare:setEnabled( self.ctrl.boxData[self.index].leftShareNum > 0)
        self.state = UI_STATE.GUESS 
        self:refreshUI()
    end,self.index)
end
function BlindBoxOpenView:onClickAtlas()
    if self.m_theme then
        self.ctrl:showAtlasViewTheme(self.m_theme)
    else
        self.ctrl:showAtlasView()
    end
end
function BlindBoxOpenView:onEnter( )
    self:setTitleName(getLang("9461735"))
    registerScriptObserver(self, self.refreshUI, "BlindBox_guess")
    
end
function BlindBoxOpenView:onExit( )
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry) 
    end
   
    unregisterScriptObserver(self, "BlindBox_guess")
    unscheduleUpdate(self)
end

function BlindBoxOpenView:onCleanup()
    self:unscheduleUpdate()
end

function BlindBoxOpenView:setAni(aniName)
    --添加动画
    if not  self.ani then     
        local name = 'BlindBox'
        if self.m_theme then
            name = 'BlindBox_'..self.m_theme
        end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       
        self.ani = utils.createSpine( name )
        if  self.ani then
            self.ui.m_aniBox:addChild( self.ani)
        end
    end
    if self.ani then
     self.ani:setAnimation(0, aniName, true)
    end
    --创建列表数据
    self:setCircleScroll()
   
end
--循环滚动列表
function BlindBoxOpenView:setCircleScroll()
    if self.clipNode then
        return
    end
    local viewSize = self.ui.m_aniListview:getContentSize()
    local clipNode = CCClipNode:call("create", viewSize.width, viewSize.height)
    clipNode  = tolua.cast(clipNode , "cc.Node")
    self.ui.m_aniListview:addChild(clipNode)
    self.clipNode = clipNode
    local realNum = 5 
    local cardCellList = {}
    for i=1,realNum do
        local cell  = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
        cell:refreshCell(self.allData[i])
        local cellSize = cell:getContentSize()
        clipNode:addChild(cell)
        cell:setPositionX(cellSize.width*(i-1))
        table.insert(cardCellList,cell)
    end
    self.cardCellList = cardCellList
    self.endDataIdx = realNum
    self.realNum = realNum
     --开启列表循环运动
     scheduleUpdate(self,self.updateListScroll)
end
function BlindBoxOpenView:updateListScroll(dt)
    local isChangePos = false
    for i,cell in ipairs(self.cardCellList) do
        local x = cell:getPositionX()
        local cellSize = cell:getContentSize() 
        if x < - cellSize.width then
            isChangePos = true
            local temp = (self.endDataIdx + 1)% #self.allData 
            self.endDataIdx = temp== 0 and #self.allData or temp
            --更新cell显示
            cell:refreshCell(self.allData[self.endDataIdx])
             --更换位置
             cell:setPositionX((self.realNum-1)*cellSize.width)
        else
            cell:setPositionX(x -  SCROLL_MOVE)
        end
    end

end

function BlindBoxOpenView:createWithTheme(theme, index)
	local view = BlindBoxOpenView.new()
	Drequire("game.activity.BlindBox.BlindBoxOpenNewView_ui"):create(view, 0)
    if view:initNodeWithTheme(theme, index) then return view end
end
function BlindBoxOpenView:initNodeWithTheme(theme, index)
    self.m_theme = theme
    self:setStyle(theme)
    self:initNode(index)
    return true
end
function BlindBoxOpenView:setStyle(theme)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_tujian_bg_"..theme..".png")
	if not frame  then
		self.ui.m_spBg:setVisible(false)
		for i=1,3 do
			self.ui["m_spOldBg"..i]:setVisible(true)
		end
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_tujian_bg_"..theme..".png"))
    self.ui.m_spShaiZi:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_shaizi_"..theme..".png"))
end
return BlindBoxOpenView
