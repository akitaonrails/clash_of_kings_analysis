-- @Author:fenghaibin 
-- @Date: 2021-07-01
-- @Description: 好运街 礼包页面

local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local LuckyStreetLibaoView = class("LuckyStreetLibaoView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function LuckyStreetLibaoView:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyStreetLibaoView.ccbi",0,nil,true,
    {'onClickClose', 'onClickCommonCostBtn'})
    self:initView(data)
end

function LuckyStreetLibaoView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.LuckyStreet.LuckyStreetMgr").getInstance()
    end
    return self.m_mgrIns
end

function LuckyStreetLibaoView:initView(data)
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
    self.m_tabTag_ = 1012
    self.m_data = data
    self:registerTouchFuncs()
    self:initAnimAndParNode( )
    self:initTableView()
    self:initStaticTxt()
    self:refreshData(data)
	return true
end

--特殊特效动画在这里添加
-- [u'man_start', u'loop_down', u'man_loop', u'loop_top']
function LuckyStreetLibaoView:initAnimAndParNode( )
    local loop_top_anim = utils.createSpine( 'LuckyStreet_face', 'loop_top' )
	if loop_top_anim then
		self.ui.m_topAnim:addChild(loop_top_anim)
	end

    local loop_down_anim = utils.createSpine( 'LuckyStreet_face', 'loop_down' )
	if loop_down_anim then
		self.ui.m_downAnim:addChild(loop_down_anim)
	end

    local man_anim = utils.createSpine( 'LuckyStreet_face' )
    if man_anim then
        local function CallBack(event)
            if event.animation == "animation" and event.type == "complete" then 
                man_anim:setAnimation(0, "man_loop", true)
            end
        end
        man_anim:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
        man_anim:setAnimation(0, "man_start", false)
        self.ui.m_manAnim:addChild(man_anim)
    end

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/"
    local particle = ParticleController:call("createParticleForLua", plistPath.."dot_color.plist")
    if particle then 
        particle:setContentSize(cc.size(99999,99999))
        self.ui.m_topPar:addChild(particle)
    end
end

function LuckyStreetLibaoView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_manName, getLang('690197') },
        {self.ui.m_manSayTxt,getLang('690198') },
        {self.ui.m_desCenter,getLang('690194') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function LuckyStreetLibaoView:refreshData(data)
    local allLibaoList = LiBaoController.getInstance():getExchangeListByShowType(data.giftShowType)
    self.m_allLibaoList = allLibaoList
    local mergeLibaoList =  ModifyLibaoMgrInst:_mergeGroupData(allLibaoList)
    local exchangeData = mergeLibaoList and mergeLibaoList[1] or nil
    self.ui.m_limitTxt:setString(getLang('690195', table.concat({data.userBuyNum, '/', data.userBuyLimit})))
    self:refreshView(exchangeData)
end

function LuckyStreetLibaoView:refreshView(exchangeData)
    if not table.isNilOrEmpty(exchangeData) then
        self.m_sameGroupData = ModifyLibaoMgrInst:getSameGroupData(exchangeData, self.m_allLibaoList)
        local p_arr = string.splitNSep( exchangeData.item, "|;" )
        table.reverse(p_arr)
        self:setTableViewDataSource("m_contentTable", p_arr)

        local newPrice = LuaController:call("getDollarString", exchangeData.dollar, exchangeData.product_id)
        self.ui.m_newDownPriceLabel:setString(newPrice)

        local oldPrice = LuaController:call("getDollarString", exchangeData.oldprice, "")
        self.ui.m_oldDownPriceLabel:setString(oldPrice)
    end
    self.exchangeData = exchangeData
    self:refreshGroupTab()
end

function LuckyStreetLibaoView:initTableView()
    TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.LuckyStreet.LuckyStreetLibaoCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		5, "LuckyStreetLibaoCell")
end

function LuckyStreetLibaoView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyStreetLibaoView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function LuckyStreetLibaoView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function LuckyStreetLibaoView:onTouchMoved(x, y)
end

function LuckyStreetLibaoView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function LuckyStreetLibaoView:onClickClose()
    self:closeSelf()
end

function LuckyStreetLibaoView:onClickCommonCostBtn( pSender )
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
	if not table.isNilOrEmpty(self.exchangeData) then
		LiBaoController.getInstance():callPayment(self.exchangeData.id)
	end
end

function LuckyStreetLibaoView:onEnter()
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    self.ui.m_manSayTxt:setScaleY(0)
    local sct = cc.ScaleTo:create(0.2, 1)
    self.ui.m_manSayTxt:runAction(sct)
end

function LuckyStreetLibaoView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function LuckyStreetLibaoView:onPayFinished()
    self.m_data.userBuyNum = tostring(atoi(self.m_data.userBuyNum) + 1)
    if self.m_data.userBuyNum == self.m_data.userBuyLimit then
        self:closeSelf()
    else
        self:refreshData(self.m_data)
    end
end

function LuckyStreetLibaoView:refreshGroupTab(  )
    local childTag = self.m_tabTag_
    local tab_comp = self.ui.m_tabNode:getChildByTag(childTag)
    if tab_comp then
        self.ui.m_tabNode:removeChildByTag(childTag)
        tab_comp = nil
    end
    if not self:isEnableGroupTabBtn() then
        return
    end
    local _,ori_showIndex = table.find(self.m_sameGroupData,function ( cur )
        return cur.id == self.exchangeData.id
    end)
    if not tab_comp then
        tab_comp = Drequire("game.LiBao.LibaoGroupBtn").create(
            self:initExchangeInfo(),handler(self,self.handleBtnClick),nil,ori_showIndex)
        tab_comp:setTag(childTag)
        tab_comp:setScale(0.75)
        self.ui.m_tabNode:addChild(tab_comp)
        tab_comp:setCurShow(ori_showIndex)
    end
end

function LuckyStreetLibaoView:handleBtnClick( tab_idx )
    local libaoData = self.m_sameGroupData[tab_idx]
    self:refreshView(libaoData)
end

function LuckyStreetLibaoView:isEnableGroupTabBtn(  )
    return not table.isNilOrEmpty(self.m_sameGroupData)
end

function LuckyStreetLibaoView:initExchangeInfo()
    local res = {}
    for k,v in ipairs(self.m_sameGroupData) do
        table.insert(res,LuaController:call("getDollarString", v.dollar, v.product_id))
    end
    return res
end

return LuckyStreetLibaoView