-- @Author:fenghaibin 
-- @Date: 2022-12-15
-- @Description: 五龙送福活动 主页面

local FiveDragonsBlessingView = class("FiveDragonsBlessingView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function FiveDragonsBlessingView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanShop_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FiveDragonsBlessingView.ccbi",0,nil,true,
    {"onClickBtnFaq","onClickShop","onClickGet"})
	self:initView()
end

function FiveDragonsBlessingView:initView()
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:initStaticTxt()
    self:getMgrIns():reqData()
    self.m_rwdListNodeSize = self.ui.m_rwdList:getContentSize()
    self:initTableView()
    self.ui.m_btnGet:setEnabled(false)
    return true
end

function FiveDragonsBlessingView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_headTxt, getLang('52512525')},
        -- {self.ui.m_headTxt2, getLang('52512527')},
        {self.ui.m_headTxt3, getLang('52512531')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnShop, getLang('52512539')},
        {self.ui.m_btnGet, getLang('52512526')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function FiveDragonsBlessingView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FiveDragonsBlessing.FiveDragonsBlessingMgr").getInstance()
    end
    return self.m_mgrIns
end

function FiveDragonsBlessingView:refreshView(data)
    if not self.m_hadInit then
        self.m_hadInit = true
        local rewardId = self:getMgrIns():getCurDataMem('configRewardId')
        local itemData = self:getMgrIns():getRewards(rewardId)
        if itemData then
            self:createRwdIcons(itemData.data, self.ui.m_rwdList, self.m_rwdListNodeSize)
        end
        self.m_taskData = self:getMgrIns():getTaskData()
        self:setTableViewDataSource("m_contentTable", self.m_taskData)
    end

    local exchangeData = self:getMgrIns():getCurDataMem('exchangeConfigs')
    self.ui.m_btnGet:setEnabled(false)
    if not table.isNilOrEmpty(exchangeData) then
        local allCollect = true
        for k,v in ipairs(exchangeData) do
            local label = self.ui['m_cardTxt' .. k]
            label:setColor(cc.c3b(0,255,0))
            local count = atoi(utils.getItemNum(v.itemId))
            label:setString(string.join('', '(', count, '/1)'))
            if count <= 0 then
                label:setColor(cc.c3b(141,141,141))
                allCollect = false
            end
        end
        local receiveId = self:getMgrIns():getCurDataMem('receiveId')
        if not string.isNilOrEmpty(receiveId) then
            self.ui.m_btnGet:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('101312'))
        elseif allCollect then
            self.ui.m_btnGet:setEnabled(true)
        end

        self.ui.m_collectState:removeAllChildren()
        local txt = string.join('', '<s 18><c FFFFFFFF>', getLang('52512527'), '<s 18><c FC0107FF>(', getLang('52512528'),')')
        if allCollect then
            txt = string.join('', '<s 18><c FFFFFFFF>', getLang('52512527'), '<s 18><c 00F900FF>(', getLang('52512529'),')')
        end
        local contentLabel = IFHyperlinkText:call("create",txt,cc.size(300,0), false)
        contentLabel:setAnchorPoint(ccp(0, 0.5))
        self.ui.m_collectState:addChild(contentLabel)

        self.ui.m_dayCountTxt:setString(getLang('52512530',self:getMgrIns():getCurDataMem('dayDropCount')))
    end
end

function FiveDragonsBlessingView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
end

function FiveDragonsBlessingView:onEnter()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52512524"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
end

function FiveDragonsBlessingView:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function FiveDragonsBlessingView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52512597")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FiveDragonsBlessingView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function FiveDragonsBlessingView:onClickShop(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    local view = Drequire("game.activity.FiveDragonsBlessing.FiveDragonsBlessingShop"):create()
    PopupViewController:addPopupView(view)
end

function FiveDragonsBlessingView:createRwdIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdScrollView = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdScrollView)
    return rwdScrollView
end

function FiveDragonsBlessingView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.FiveDragonsBlessing.FiveDragonsBlessingCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "FiveDragonsBlessingCell")
end

function FiveDragonsBlessingView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FiveDragonsBlessingView:onClickGet(pSender, event)
    if utils.delayClickBtn( pSender, 1.5 ) then
        return
    end
    self:getMgrIns():reqReceiveRwd()
end

return FiveDragonsBlessingView
