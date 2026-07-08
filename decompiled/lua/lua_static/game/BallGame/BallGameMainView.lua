--小球入口界面
local BallGameMainView = class('BallGameMainView', cc.Node)
local BallGameCtl = require("game.BallGame.BallGameCtl").getInstance()

function BallGameMainView:create(viewSize)
    local view = BallGameMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BallGame_face")
    Drequire("game.BallGame.BallGameMainView_ui"):create(view, 0,viewSize)
    if view:initView() then
        return view
    end
end
function BallGameMainView:ctor()
    self.gameConfig = BallGameCtl:getGameConfig()
end
function BallGameMainView:initView()
    --初始化
    self.isHideBtn = BallGameCtl:getLocalRecord()
    self.ui.m_sprHideBtn:setVisible(self.isHideBtn)
    --debug
    self.ui.m_btnDebug:setVisible(LUA_DEBUG == 1)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDebug, "debug")
    return true
end
function BallGameMainView:refreshUI()
    local levelConfig = self.gameConfig:getLevelConfigByLv(BallGameCtl.curLevel)
    if not levelConfig then return end
    self.rewardId = levelConfig.reward
    self:getRewardBack()
    local isUnlock,unlockData = self.gameConfig:getIsLevelUnlock(levelConfig)
    local nextConfig = self.gameConfig:getNextLevelConfig(levelConfig)
    --是否通关
    local isPass =  BallGameCtl.isReward and nextConfig == nil
    self.ui.m_btnStart:setVisible(isUnlock and not isPass)
    self.ui.m_btnStart:setEnabled(isUnlock and not BallGameCtl.isReward)
    self.ui.m_lbFinish:setVisible( isUnlock and isPass)
    --没解锁 显示解锁条件
    self.ui.m_lbUnlock:setVisible(not isUnlock)
    self.ui.m_lbUnlock:setString(self.gameConfig:getLvUnlockDesc(levelConfig))
    self.ui.m_lbTitle:setString(getLang(levelConfig.name))
    self:createDescScrollView(levelConfig)
   
end
function BallGameMainView:createDescScrollView(levelConfig)
    self.ui.m_nodeDesc:removeAllChildren()
    local viewSize = self.ui.m_nodeDesc:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView) 
    --添加数据 
    local _,winData = self.gameConfig:getIsLevelWin(levelConfig)
    local _,failedData = self.gameConfig:getIsLevelFailed(levelConfig)

    local winNode,winheight = self:createDescCell(getLang("52396223"),winData,viewSize.width)
    local failedNode,failedHeight = self:createDescCell(getLang("52396224"),failedData,viewSize.width)
    scrollView:addChild(winNode)
    scrollView:addChild(failedNode)

    local allHeight = winheight + failedHeight + 20
    local contentSize = CCSize(viewSize.width, allHeight)
    scrollView:setContentSize(contentSize)
    winNode:setPosition(ccp(0,allHeight))
    failedNode:setPosition(ccp(0,failedHeight))
    scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    scrollView:setTouchEnabled(contentSize.height > viewSize.height)
end
function BallGameMainView:createDescCell(titleDesc,data,width)
    local node = cc.Node:create()
    local height = 0
    local titleLB = cc.Label:createWithSystemFont(titleDesc, "Helvetica", 20, cc.size(width,0))
    titleLB:setColor(cc.c3b(219, 201, 145))
    titleLB:setAnchorPoint(ccp(0,1))
    node:addChild(titleLB)
    titleLB:setPosition(ccp(0,0))
    height = height + titleLB:getContentSize().height +10
    if table.isNilOrEmpty(data)  then
        --空条件 显示 "52396234"= 无
        data["0"]={desc =  getLang("52396234")} 
    end
    local i = 1
    for k,v in pairs(data) do
        local desc = i.."."..v.desc
        local descLB = cc.Label:createWithSystemFont(desc, "Helvetica", 20, cc.size(width,0))
        descLB:setAnchorPoint(ccp(0,1))
        node:addChild(descLB)
        descLB:setPosition(ccp(0,-height))
        descLB:setColor(cc.c3b(136,100,67))
        height = height + descLB:getContentSize().height 
        i = i + 1
    end
    return node,height
end
function BallGameMainView:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
		local rewardData = arrayToLuaTable(reward)
        for i, v in ipairs(rewardData) do
            v.scale = 1.1
            v.posy = 35
        end
        if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end
function BallGameMainView:onClickHideBtn()
    self.isHideBtn = not self.isHideBtn
    self.ui.m_sprHideBtn:setVisible(self.isHideBtn)
   
end
function BallGameMainView:onClickBtnStart()
  
    -- --开始游戏
    local view = Drequire("game.BallGame.BallGameView"):create()
    PopupViewController:addPopupInView(view)
end

function BallGameMainView:onEnter() 
    registerScriptObserver(self, self.refreshUI, "MSG_BALL_GAME_REFRESH")
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
    BallGameCtl:reqData()
end

function BallGameMainView:onExit()
    unregisterScriptObserver(self, "MSG_BALL_GAME_REFRESH")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    --退出界面保存到本地
    BallGameCtl:setLocalRecord(self.isHideBtn)
end
function BallGameMainView:onClickBtnDebug()
    local view = Drequire("game.BallGame.BallGameDebugView"):create()
    PopupViewController:addPopupView(view)
end
return BallGameMainView
