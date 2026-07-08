-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 商店

local ScoreMallShop = class("ScoreMallShop", cc.Layer)
function ScoreMallShop:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallShop.ccbi",0,viewSize,true,
    {'onBtnDetail'})
    self:initView(params.data)
end

function ScoreMallShop:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallShop:initView(data)
    local staticTextArr = {
		{self.ui.m_tittleSlider1,getLang( '380010' ) },
		{self.ui.m_tittleSlider2,getLang( '380011' ) },
        {self.ui.m_headTxt,getLang( '380015' ) },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    -- 380009=积分明细
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnInfoDetail, getLang('380009'))
    self:getMgrIns():getEvent('refreshShopView'):add(self.refreshView,self)
    self.shopCtl = self:getMgrIns():getShopCtl()
    self:refreshView(data)
    self:initPlayerInfo()
end

function ScoreMallShop:initPlayerInfo()
    --头像设置
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 80)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(headIcon)

    local playerName = playerInfo:getProperty("name")
    self.ui.m_playerName:setString(playerName)
    local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
    local tempTxt = '(#' .. selfServerId .. ')'
    local allianceInfo = playerInfo:getProperty("allianceInfo")	
	if allianceInfo then
		local allianceName = allianceInfo:getProperty("name")
		local shortName = allianceInfo:getProperty("shortName")
        if not string.isNilOrEmpty(allianceName) then
            tempTxt = table.concat({'(',shortName,')',allianceName,tempTxt})
        end
	end
    self.ui.m_alianceName:setString(tempTxt)
end

function ScoreMallShop:onCleanup()
    self:getMgrIns():getEvent('refreshShopView'):remove(self.refreshView,self)
end

function ScoreMallShop:refreshView(data)
    self.m_data = data
    self:updateSliderBarAndStar(data)
    self:updateView()
end

function ScoreMallShop:updateView()
    local shopTbl = self.shopCtl:getShopItemInfo()
    if not table.isNilOrEmpty( shopTbl ) then
        self.m_shopTbl = shopTbl
        self.m_currency = shopTbl[1].m_info.currId
        if not self.m_tableView then
            self:initTableView()
        else
            local offset = self.m_tableView:getContentOffset()
            self.m_tableView:reloadData()
            self.m_tableView:setContentOffset(offset)
        end
    end
    self:refreshCount()
end

function ScoreMallShop:refreshCount()
    if self.m_currency then
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_currency))
        local count = tinfo and tinfo:call("getCNT") or 0
        -- 132486=积分:{0}
        self.ui.m_countNum:setString(getLang('132486', count))
    end
end

function ScoreMallShop:onSwitchChanged(isSelect)
    if not isSelect then
        return
    end
end

-- 初始化滑动条
function ScoreMallShop:updateSliderBarAndStar(data)
    local star = atoi(data.curStar) + 1
    for i = 1, 5 do
        self.ui['m_star'..i]:setVisible(i <= star)
    end
    local curScore = atoi(data.monthIntegral)
    for idx = 1, 2 do
        local labelName = 'm_pointTxt' .. idx
        local barSpr = 'm_barSpr' .. idx
        local tmpIntegral = idx == 1 and data.minIntegral or data.maxIntegral
        tmpIntegral = tmpIntegral == '-1' and 'max' or tmpIntegral
        local labelStr = table.concat({data.monthIntegral,'/', tmpIntegral}) 
        self.ui[labelName]:setString(labelStr)
        local tmpScore = atoi(tmpIntegral)
        local scale_x = curScore >= tmpScore and 1 or curScore / tmpScore
        self.ui[barSpr]:setScaleX(scale_x)
    end

    if curScore < atoi(data.minIntegral) then
        -- 380014=未达到保级分数，下个月星级-1
        self.ui.m_shopDesTxt:setString(getLang('380014'))
    elseif curScore < atoi(data.maxIntegral) or data.maxIntegral == '-1' then
        -- 380013=达到保级分数，下个月星级不变
        self.ui.m_shopDesTxt:setString(getLang('380013'))
    else
        -- 380012=达到晋级分数，下个月星级+1
        self.ui.m_shopDesTxt:setString(getLang('380012'))
    end
end

function ScoreMallShop:initTableView( )
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
end


function ScoreMallShop:gridAtIndex(tab, idx)
    local tbIdx = idx + 1
    if tbIdx > #self.m_shopTbl then
        return 
    end
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.ScoreMall.ScoreMallShopCell"):create() 
    end
    cell:refreshCell(self.m_shopTbl[idx+1])
    return cell
end

function ScoreMallShop:numberOfCellsInTableView()
    return math.ceil(#self.m_shopTbl / 4)
    -- return 5
end

function ScoreMallShop:numberOfGridsInCell()
    return 4
end

function ScoreMallShop:gridSizeForTable()
    return 150, 200
end

function ScoreMallShop:onBtnDetail()
    local view = Drequire('game.ScoreMall.ScoreMallDetail'):create()
    if view then
        PopupViewController:addPopupView(view)
    end
end

function ScoreMallShop:onEnter()
	registerScriptObserver(self, self.onBuyClicked, "on_score_mall_shop_buy")
    registerScriptObserver(self, self.updateView, self.shopCtl.m_buyShopItemNotifyKey)
    registerScriptObserver(self, self.refreshCount, MSG_TOOL_CHANGE)
end

function ScoreMallShop:onExit()
	unregisterScriptObserver(self, "on_score_mall_shop_buy")
    unregisterScriptObserver(self, self.shopCtl.m_buyShopItemNotifyKey)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function ScoreMallShop:onBuyClicked(dict)
    local shopId = dict:objectForKey("shopId"):getCString()
    local count = dict:objectForKey("count"):getValue()
    if shopId and count and count > 0 then
		self.shopCtl:buyShopItem(shopId, count)
	end
end

return ScoreMallShop