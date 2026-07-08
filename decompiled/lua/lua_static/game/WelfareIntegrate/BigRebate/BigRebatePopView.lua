-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利 弹窗

local BigRebatePopView = class("BigRebatePopView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local MAX_BLESS_CHAR = '30'
function BigRebatePopView:ctor(exchangeId, rwdData)
    utils.getExtendClass( "Template_ui" ):create(self,"BigRebatePopView.ccbi",0,nil,true,
    {'onClickCloseBtn'})
    self:initView(exchangeId, rwdData)
end

function BigRebatePopView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.WelfareIntegrate.BigRebate.BigRebateMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function BigRebatePopView:initView(exchangeId, rwdData)
    self:registerTouchFuncs()
    self.m_nodeSize = self.ui.m_iconNode:getContentSize()
    self.ui.m_desLabel:setString(getLang('52092008'))
    local name_id = self:getMgrIns():getNameByExchangeId(exchangeId)
    self.ui.m_titleLabel:setString(getLang(name_id))

    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById(exchangeId)
    if table.isNilOrEmpty( exchangeData ) then
        self.ui.m_immedNode:setVisible(false)
        self.ui.m_TipNode:setPositionY(355)
        self.ui.m_contentTable:setContentSize(cc.size(520, 670))
        self.ui.m_contentTable:setPositionY(-670)
    else
        self.ui.m_immedLabel:setString(getLang('350112'))
        local itemDataTbl = string.splitNSep(exchangeData.item, '|;')
        local rewardData = {}
        table.reverse(itemDataTbl)
        for _,v in ipairs(itemDataTbl) do
            local data = {
                type = v[3] or "7",
                value = {
                    id = v[1],
                    num = v[2] or "1"
                }
            }
            table.insert(rewardData,data)
        end
        self:createIcons(rewardData, self.ui.m_iconNode, self.m_nodeSize)
    end

    if not table.isNilOrEmpty(rwdData) then
        self:initTableView()
        self:setTableViewDataSource("m_contentTable", rwdData)
    end
end

function BigRebatePopView:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 95
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createScale9Sprite", "technology_11.png")
        bg:setContentSize(cc.size(157, 24))
        bg:setScaleX(0.6)
        bg:setPositionY(20-iconCellWidth*0.5)
        v.m_sprNode:addChild(bg)

        local plistPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
        local par1 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi3.plist")
        par1:setContentSize(cc.size(99999, 99999))
	    v:addChild(par1)
    end
end

function BigRebatePopView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.BigRebate.BigRebatePopViewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "BigRebatePopViewCell")
end

function BigRebatePopView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function BigRebatePopView:closeSelf( )
    PopupViewController:call('removePopupView', self)
end

function BigRebatePopView:onCleanup()
end

function BigRebatePopView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function BigRebatePopView:onTouchMoved(x, y)
end

function BigRebatePopView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

function BigRebatePopView:onClickCloseBtn()
    self:closeSelf()
end

return BigRebatePopView