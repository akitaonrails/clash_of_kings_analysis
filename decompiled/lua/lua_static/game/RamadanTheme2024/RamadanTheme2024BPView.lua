--十周年斋月主题页 积分领奖界面
local RamadanTheme2024LevelCell = Drequire("game.RamadanTheme2024.RamadanTheme2024LevelCell")
local RamadanTheme2024BPCtl = require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance()
local RamadanTheme2024BPView = class("RamadanTheme2024BPView",
    function ( )
        return PopupBaseView:create()
    end)

RamadanTheme2024BPView.__index = RamadanTheme2024BPView

function RamadanTheme2024BPView:create()
    local view = RamadanTheme2024BPView.new()
    Drequire("game.RamadanTheme2024.RamadanTheme2024BPView_ui"):create(view, 1)
    
    if view:initView() then
       return view
    end
end

function RamadanTheme2024BPView:initView()
    self:getReward()
    self:initSpine()
    self:initTableView()
    self.lastPro = 0
    RamadanTheme2024BPCtl:reqUIData()
    	--活动倒计时
	local et = ActivityController.getInstance():getActRangeTime(RamadanTheme2024BPCtl.activityId)
	if et then
		et = et - GlobalDataCtr.timeZone*60*60
	    utils.attachCDForLabel( self.ui.m_labelTime, et)
	end
	self.m_levelData = {}
    self.giftIds = RamadanTheme2024BPCtl:getGiftIds()
    self:refreshUI()
     -- 打点
     LogController:postEventLog("BI_THEMEPAGE_BP_2024_OPEN", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})

     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getAllBtn, getLang("164205"))
    return true
end
function RamadanTheme2024BPView:initSpine()
    local params = {}
    params.tblParticles = {"bp-xingkong-lizi.plist"}
    params.tblPositions = {cc.p(0,0)}
    params.isCreateNewParNode = true
    local par = createParticlesNode(params)
    --self.ui.m_nodePar:addChild(par)
    local params = {}
    params.tblParticles = {"bp-dengjitishi1.plist","bp-dengjitishi2.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    local par1 = createParticlesNode(params)
    self.ui.m_nodeEffect:addChild(par1)    
    -- banner特效
    local bannerSpine = utils.createSpine("RamadanTheme2024_bp_banner","animation")
    if bannerSpine then
        self.ui.m_bannerSpine:addChild(bannerSpine)
        self.ui.m_bannerPic:setVisible(false)
       -- bannerSpine:setPosition(ccp(-320, -111))
    end
    
end
function RamadanTheme2024BPView:onClickBtnBuy(pSender)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
        return
    end
    self.ui["m_btnBuy"..tag]:setEnabled(false)
    LiBaoController.getInstance():callPayment( self.giftIds[tag])
end


function RamadanTheme2024BPView:paySuccess(ref)
	local id = ref and ref:getCString()
	if id then
        for i=1,2 do
            local tempId = self.giftIds[i]
            if tempId == id then
                RamadanTheme2024BPCtl:reqUIData1()
                break
            end
        end
	end
end

function RamadanTheme2024BPView:getReward()
    local levelData = RamadanTheme2024BPCtl:getBPLevelConfigs()
    local list = {}
    for i,v in ipairs(levelData) do
        local rewards1 = GlobalData:call("getCachedRewardData", v.free_reward)
        if not rewards1 then
           table.insert(list,v.free_reward)
        end
        local rewards2 = GlobalData:call("getCachedRewardData", v.pay_reward)
        if not rewards2 then
           table.insert(list,v.pay_reward)
        end
        local rewards3 = GlobalData:call("getCachedRewardData", v.super_pay_reward)
        if not rewards3 then
           table.insert(list, v.super_pay_reward)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
     end
end
function RamadanTheme2024BPView:refreshUI()
    local levelData = RamadanTheme2024BPCtl:getBPLevelConfigs()
    self.m_levelData = levelData
    local curLevel,curExp,maxExp = RamadanTheme2024BPCtl:getCurLevelData()

    local maxLv = RamadanTheme2024BPCtl:getMaxLv()
    --达到最大等级30级以后， 进度条显示30级数据
    if curLevel + 1 > maxLv then
        curLevel = maxLv
        maxExp = levelData[maxLv].exp - levelData[maxLv - 1].exp
        curExp = maxExp
    end
    local curPro = curExp/maxExp
    --积分进度条动画
    if self.lastPro ~= curPro then
       self:playBarAction(self.lastPro,curPro,self.ui.m_sprProcess)
       self.lastPro = curPro
    else
        self.ui.m_sprProcess:setScaleX(curPro)
    end
    local offest = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if offest.y < 0 then
        self.m_tableView:setContentOffset(offest)
    end
    if offest.y > 0 then
        --首次进入是显示到当前等级附近 播放动作
        local minY =  self.m_tableView:getViewSize().height - self.m_tableView:getContentSize().height
        local pos = math.max(curLevel-1,0)
        local y =  math.min(minY + 150 * pos,-1) 
        local startY = math.max(y - 150*2,minY)
        if startY < y then
            self:playTBAction(startY,y,self.m_tableView)
        else
            self.m_tableView:setContentOffset(ccp(0,y))
        end
    end
    

    self.ui.m_labelLevel:setString("LV."..curLevel)

    if  curExp >= maxExp then 
        self.ui.m_labelProcess:setString("MAX")
    else 
        self.ui.m_labelProcess:setString(getLang("176193", curExp, maxExp))
    end 
   
    self.ui.m_sprProcess:setScaleX(curExp/maxExp)
 
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    for i=1,2 do
        local giftId = self.giftIds[i]
        local giftItem = GoldExchangeList[giftId]
        local isBuy =RamadanTheme2024BPCtl:isGiftBuy(giftId)
        self.ui["m_btnBuy"..i]:setEnabled(not isBuy)
        local price = (giftItem and not isBuy) and   LuaController:call("getDollarString", giftItem.dollar, giftItem.product_id)   or getLang("50030115")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnBuy"..i], price)
    end
    local len = #levelData
    self.ui.m_lbDesc1:setString(getLang("52665626",levelData[len].exp))

    if CCCommonUtilsForLua:isFunOpenByKey("the_ramadan_bp_one_key_receive_open") then
        local levels = self:getRewardLevels()
        self.ui.m_getNode:setVisible(levels ~= "")
    end
end

function RamadanTheme2024BPView:initTableView(  )
	local tableSize = self.ui.m_content:getContentSize()
	local tableView = cc.TableView:create(tableSize)
	self.m_tableView = tableView
	self.ui.m_content:addChild(tableView)
    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local tableCellAtIndex = function(tab, idx)
        return self:tableCellAtIndex(tab, idx)
    end
    local numberOfCellsInTableView = function(tab)
        return self:numberOfCellsInTableView(tab)
    end
	tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

	tableView:setDelegate()
    tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
   
end
function RamadanTheme2024BPView:cellSizeForTable(tab, idx)
    local levelData = RamadanTheme2024BPCtl:getBPLevelConfigs()
    if idx == #levelData -1 then
        return 640,155
    end
	return 640, 150
end

function RamadanTheme2024BPView:tableCellAtIndex(tab, idx)
	if (idx >= #self.m_levelData) then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.RamadanTheme2024.RamadanTheme2024LevelCell"):create()
    end
    cell:refreshCell(self.m_levelData[idx + 1], idx)
	return cell
end

function RamadanTheme2024BPView:numberOfCellsInTableView(tab)
	return #self.m_levelData
end

function RamadanTheme2024BPView:playBarAction(startPro,endPro,bar)
	local time = math.abs( endPro - startPro ) * 1
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
        bar:setScaleX(pro)
	end)
	bar:stopAllActions()
	bar:runAction(action)
end
function RamadanTheme2024BPView:playTBAction(startY,endY,tableview)
    local time = math.abs( startY - endY ) * 1/1000
    local action =   cc.ActionFloat:create(time,startY,endY,function ( pro )
        tableview:setContentOffset(ccp(0,pro))
	end)
	tableview:stopAllActions()
	tableview:runAction(action)
end
function RamadanTheme2024BPView:getRewardLevels()
    local curLevel = RamadanTheme2024BPCtl.curLevel
    local levels = ""
    local count = 1
  
    for i = 1, #self.m_levelData - 1, 1 do
        local info = self.m_levelData[i]
        local level = not info.isLoop and tonumber(info.level) or  i 
        --是否已经购买礼包
        local giftIds = RamadanTheme2024BPCtl:getGiftIds()
        --奖励
        local rewardIds = {info.free_reward,info.pay_reward,info.super_pay_reward}
        for j,rewardId in ipairs(rewardIds) do
            local isCanReward =  curLevel >= level
            if j > 1 then
                local giftId = giftIds[j-1]
                local isBuy = RamadanTheme2024BPCtl:isGiftBuy(giftId)
                isCanReward = isCanReward and isBuy
            end
     
            local rewardState = RamadanTheme2024BPCtl:getRewardState(level,j)
            if isCanReward and rewardState == false and count <= 15 then
                levels = (levels == "" and "" or (levels..";")) .. level 
                count = count + 1
                break
            end                    
        end
    end
    return levels
end
function RamadanTheme2024BPView:onEnter()
    local name = RamadanTheme2024BPCtl:getActName()
    self.ui.m_titleTxt:setString(name)
    gNotifierCenter:listen("msg_RamadanTheme2024BP_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function RamadanTheme2024BPView:onExit( ... )
	gNotifierCenter:ignore("msg_RamadanTheme2024BP_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function RamadanTheme2024BPView:onClickHelp()
	local desc = RamadanTheme2024BPCtl:getActDesc()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc)
	PopupViewController:addPopupView(view)
end
function RamadanTheme2024BPView:onGetAllClick()
    local taskIds = self:getRewardLevels()
    RamadanTheme2024BPCtl:reqTasksAllReward(taskIds)
end
return RamadanTheme2024BPView