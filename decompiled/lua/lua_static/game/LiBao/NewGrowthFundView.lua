local NewGrowthFundView = class("NewGrowthFundView", 
    function() 
        return PopupBaseView:create()
    end
)
NewGrowthFundView.__index = NewGrowthFundView
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local _newGrowthFundCell = Drequire("game.LiBao.NewGrowthFundCell")

function NewGrowthFundView:create()
    -- body
   local view = NewGrowthFundView.new()
     CCLoadSprite:call("loadDynamicResourceByName", "manual")


     local winSize =  GlobalDataCtr.setViewCokPaymentLayerSize( GlobalDataCtr.getContentSizeByCokPayment(view),66)
    

    utils.getExtendClass( "Template_ui" ):create(view,"GrowthFundView_new.ccbi",0,cc.size(winSize.width,winSize.height - 66),true, 
        {"onClickBtnBack", "onTipBtnClick", "onClickBtn1","onClickBtn2","onClickBtn3", "onBuyButtonClick"})

        GlobalDataCtr.setViewCokPaymentLayerOffestY(view.ui.m_rootNode,66)

    if view:initView() then
        return view
    end
end

function NewGrowthFundView:initView()
   
	self:call("setViewSwallowTouch", true)
    self.ctr = require("game.LiBao.NewGrowthFundController").getInstance()
    -- 初始化数据

    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    self:initDataInfo()
    if self.m_data == nil then
        return false
    end
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_1, getLang("9461845"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_2, getLang("9461846"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab_3, getLang("9461847"))
    self.m_tabBtn = {self.ui.m_btnTab_1, self.ui.m_btnTab_2, self.ui.m_btnTab_3}

    local pageInfo = ActivityPageController:getDailyPageInfo("9012593")
    if pageInfo == nil then
        return false
    end
    local name = pageInfo:getName()
    self.ui.m_titleTxt:setString(name)
    self.ui.m_buttonBGNode:setVisible(true)
    self:initTableView()
    self:onClickTabBtn(1)

    local sf = pageInfo:getAdFrame()
    if not sf then
        sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("daily_activity_1.png")
    end
    if sf then
        self.ui.m_picSprite:setSpriteFrame(sf)
    end

    return true 
end


function NewGrowthFundView:onCleanup()
   
end 
function NewGrowthFundView:initDataInfo()
    self.m_data = self.ctr:getDataInfo()
    local dataList = {}
    if self.m_data.confArr then
        dataList[1] = self.m_data.confArr
    end
    if self.m_data.confArr1 then
        dataList[2] = self.m_data.confArr1
    end
    if self.m_data.confArr2 then
        dataList[3] = self.m_data.confArr2
    end
    self.m_dataInfo = dataList
    self.m_packageInfo = self.m_data.packageInfo
    self.mainCityLv = FunBuildController:call("getMainCityLv")
	if self.mainCityLv >= 30 then
		self.mainCityLv = self.mainCityLv + FunBuildController:call("getMainCityHonorLv")
	end
end

function NewGrowthFundView:onClickTabBtn(index)
    if self.m_curIndex == index then
        return
    end
    self.m_curIndex = index
    for i, btn in pairs(self.m_tabBtn) do
        btn:setEnabled(i ~= index)
    end
    self:showIndexTab(index)
end

function NewGrowthFundView:showIndexTab(index)
    local tbl = {
        "9401187",
        "176383",
        "176384"
    }
    self.ui.m_detailLabel:setString(getLang(tbl[index]))
    self:initRewardList()
    self:setExchangeBtn()
end

function NewGrowthFundView:setExchangeBtn()
    local package = self.m_packageInfo[self.m_curIndex]
    local btnShow = false
    local txt = "133088"
    if package.isBuy == "0" then
        local dataInfo = self.m_dataInfo[self.m_curIndex]
        local limitLv = tonumber(dataInfo[1].lv)
        if self.mainCityLv >= limitLv then
            self.m_itemData = LiBaoController.getInstance():getGoldExchangeItemById(package.exchangeId)
            if self.m_itemData then
                local label = LuaController:call("getDollarString", self.m_itemData.dollar, self.m_itemData.product_id)
               -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, label)
                self.ui.m_buyButton:setEnabled(true)
                self.ui.m_pLabelPrice:setString(label)
                if self.payButton then 
                    local  bullionPrice = math.ceil(tonumber( self.m_itemData.dollar or 0))
                    self.payButton:setString(bullionPrice)
                end 

                return
            else
                txt = "108805"
            end
        end
    else
        txt = "169108"
    end
   -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyButton, getLang(txt))
    self.ui.m_pLabelPrice:setString( getLang(txt))
    if self.payButton then 
        self.payButton:setString(getLang(txt),false)
    end
    self.ui.m_buyButton:setEnabled(false)
end

function NewGrowthFundView:onEnter()
    UIComponent:call("showPopupView", 1)
    gNotifierCenter:listen(MSG_PAY_FAILED, self.onPayFailed, self)
    gNotifierCenter:listen(Events.GrowthFundNotice, self.onPayFinished, self)
end

function NewGrowthFundView:onExit()
    gNotifierCenter:ignore(MSG_PAY_FAILED, self.onPayFailed, self)
    gNotifierCenter:ignore(Events.GrowthFundNotice, self.onPayFinished, self)
end

function NewGrowthFundView:onPayFinished(data)
    self:initDataInfo()
    self:initRewardList()
    self:setExchangeBtn()
end

function NewGrowthFundView:onPayFailed()
    self.ui.m_buyButton:setEnabled(true)
end

function NewGrowthFundView:onBuyButtonClick()
    if not self.m_itemData then
        return
    end
    self.ui.m_buyButton:setEnabled(false)
    self.ctr:onPayGrownFund(self.m_curIndex)
    
    -- LuaController:call("callPayment", self.m_itemData.id)
    -- dump("NewGrowthFundView:onBuyButtonClick 5555555")
end

--处理下方奖励部分逻辑
function NewGrowthFundView:initRewardList()
    local curConfArr = self.m_dataInfo[self.m_curIndex]
    if not curConfArr then 
        dump("error, curConfArr is nil166+++")
        return
    end
    local package = self.m_packageInfo[self.m_curIndex]
    dump(package, "NewGrowthFundView:initRewardList package is:")
    local data = {}
    for i, conf  in pairs(curConfArr) do
        data[i] = {
            itemData = conf,
            parent = self.ui.m_infoList,
            curLevel = self.mainCityLv,
            hasBuy = package.isBuy == "1"
        }
    end
    self.m_curDataTbl = data
    self:setTableViewDataSource(data)
end

function NewGrowthFundView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_rewardViewList", 
		"game.LiBao.NewGrowthFundCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "NewbeeCastleRewardCell")
end

function NewGrowthFundView:cellSizeForTable(tab, idx)
    local num = 0
    local tbl = self.m_curDataTbl[idx+1]
    if tbl then
        num = #tbl.itemData.reward
    end
    local size = _newGrowthFundCell.getCellSize(num)

    return size.width, size.height
end

function NewGrowthFundView:setTableViewDataSource(data)
	TableViewSmoker:refreshTableView(self.ui, "m_rewardViewList", data)
end

function NewGrowthFundView:onClickBtnBack()
    dump("NewGrowthFundView:onClickBtnBack ~~~~")
	PopupViewController:call("removePopupView", self)
end

function NewGrowthFundView:onTipBtnClick()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461849")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function NewGrowthFundView:onClickBtn1()
    self:onClickTabBtn(1)
end
function NewGrowthFundView:onClickBtn2()
    self:onClickTabBtn(2)
end
function NewGrowthFundView:onClickBtn3()
    self:onClickTabBtn(3)
end

return NewGrowthFundView






