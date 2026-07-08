--[[ 
    首充礼包界面
    2019.7.17   Awen
 ]]
local integrateFirstChargeLayer = class("integrateFirstChargeLayer", function() return cc.Layer:create() end)

local FirstChargeController = require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance()

function integrateFirstChargeLayer:create()
    local view = integrateFirstChargeLayer.new()
    Drequire("game.WelfareIntegrate.firstCharge.integrateFirstChargeLayer_ui"):create(view, 0)
    view:initPaymentButton()
    return view
end


function integrateFirstChargeLayer:initPaymentButton()

    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
end 
function integrateFirstChargeLayer:initView()
    Dprint("integrateFirstChargeLayer:initView")
    
    local _giftList = FirstChargeController:getGiftList()
    if _giftList == nil or #_giftList < 1 then
        Dprint('integrateFirstChargeLayer:initView [error giftlist is empty]')
        self:clearGift()
        return
    end
    
    self.v_giftInfo = _giftList[1]
    if self.v_giftInfo == nil then 
        Dprint('integrateFirstChargeLayer:initView [error info is nil]')
        self:clearGift()
        return 
    end
    self.ui.m_btnBuy:setEnabled(true)
    -- dump(self.v_giftInfo, 'integrateFirstChargeLayer:initView')
    -- 宣传图
    if self.v_giftInfo.id == "-1" then
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        self.ui.m_sprAd:setSpriteFrame(frame)
    else
        local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
        local popImg = self.v_giftInfo.popup_image
        local curLanguage = LocalController:call("getLanguageFileName")
        if curLanguage == "zh_CN" then
            curLanguage = "CN"
        elseif curLanguage == "zh_TW" then
            curLanguage = "TW"
        else
            curLanguage = string.upper(curLanguage)
        end

        local frame
        if curLanguage then
            local cfg_file = _rootPath .. "/resources/"..popImg.."_localize.lua"
            local localizeList = nil
            if cc.FileUtils:getInstance():isFileExist(cfg_file) then
                localizeList = require("resources/"..popImg.."_localize.lua")
            end
            if localizeList then
                if localizeList[curLanguage] then
                    loadLuaResource(_rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
                end
            else
                loadLuaResource(_rootPath .. "/resources/"..popImg.."_localize.plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
                if frame == nil then
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
                end
            end
        end

        if not frame then
            loadLuaResource(_rootPath .. "/resources/"..popImg..".plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
            end
        end

        if not frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
        end

        if not frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        end

        self.ui.m_sprAd:setSpriteFrame(frame)
    end

    -- 价值
    self.ui.m_nodeWorth:removeAllChildren()
    local _text = getLang(self.v_giftInfo.name, self.v_giftInfo.price)
    local _richText = IFHyperlinkText:call("create", _text, cc.size(420, 30), true)
    self.ui.m_nodeWorth:addChild(_richText)

    -- 倍率
    local _rate = atoi(self.v_giftInfo.percent)
    if _rate > 0 then
        self.ui.m_labelRate:setString(_rate .. "%")
    else
        self.ui.m_nodeRate:setVisible(false)
    end

    -- 描述
    self.ui.m_nodeDesc:removeAllChildren()
    local _richDesc = IFHyperlinkText:call("create", getLang(self.v_giftInfo.m_slogan), cc.size(300, 30), true)
    _richDesc:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_nodeDesc:addChild(_richDesc)

    -- 金币数
    self.ui.m_labelGold:setString(self.v_giftInfo.gold_doller)
    self.ui.m_labelBuyOne:setVisible(self.v_giftInfo.popup_image ~= "envelope_gift")

    -- 价格
    local _price = LuaController:call("getDollarString", self.v_giftInfo.dollar, self.v_giftInfo.product_id)
  --  CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnBuy, _price)
    self.ui.m_pLabelPrice:setString(_price)


    if  self.payButton then 
        local  bullionPrice = math.ceil(tonumber(self.v_giftInfo.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 

    -- 奖励
    local _rewardList = {}
    for i, data in pairs(string.split(self.v_giftInfo.item, "|") or {}) do
        local tmp = string.split(data, ";")
        if tmp and #tmp >= 2 then
            table.insert(_rewardList, {type = 0, itemId = tmp[1], num = atoi(tmp[2])})
        end
    end
    for i, data in pairs(string.split(self.v_giftInfo.equipment, "|") or {}) do
        local tmp = string.split(data, ";")
        if tmp and #tmp >= 2 then
            table.insert(_rewardList, {type = 1, itemId = tmp[1], num = atoi(tmp[2])})
        end
    end
    self.ui:setTableViewDataSource("m_tableView", _rewardList)
end

function integrateFirstChargeLayer:refreshCell(info, idx)
    self:initView()
end



-- 购买后刷新
function integrateFirstChargeLayer:refreshIAP(ref)
	local id = ref and ref:getCString()
	if id then
		if id == self.v_giftInfo.id then
            FirstChargeController:addPayId(self.v_giftInfo.id)
            self:initView()
		end
	end
end

function integrateFirstChargeLayer:onEnter()
    registerScriptObserver(self, self.refreshIAP, PAYMENT_COMMAND_RETURN)
end

function integrateFirstChargeLayer:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

-- 点击购买
function integrateFirstChargeLayer:onClickBtnBuy( )
    Dprint('integrateFirstChargeLayer:onClickBtnBuy')
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.v_giftInfo == nil then return end
    LiBaoController.getInstance():callPayment(self.v_giftInfo.id)
end

-- 清理活动
function integrateFirstChargeLayer:clearGift()
    -- 去掉主界面右上角icon
    CCSafeNotificationCenter:postNotification("FirstChargeIcon:closeIcon")    

    -- 去掉日常奖励入口
    CCSafeNotificationCenter:postNotification("WelfareIntegrateMainView:initHeadTableView")    
end

return integrateFirstChargeLayer