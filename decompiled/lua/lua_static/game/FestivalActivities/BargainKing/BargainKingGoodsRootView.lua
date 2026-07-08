local BargainKingGoodsRootView = class("BargainKingGoodsRootView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")

function BargainKingGoodsRootView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"BargainKingGoodsRootView.ccbi",0,nil,true,
    {"onCloseButtonClick", "onBtnOk"})    
    TableViewSmoker:createView(self.ui, "m_tableView", "game.FestivalActivities.BargainKing.BargainKingGoodsCell", cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 5, "BargainKingGoodsCell")
	self:initView()    
end

function BargainKingGoodsRootView:onEnter()
    registerScriptObserver(self, self.updateView, "BargainKingGoodsRootView:updateView")
    local _goods = self.m_control:getGoodIds()
    if table.isNilOrEmpty(_goods) then        
        MarqueeSmoker:setText(self.ui.m_pMarquee, "52045473")
    else    
        MarqueeSmoker:setText(self.ui.m_pMarquee, "52045474")
    end
    
    LabelSmoker:setText(self.ui.m_originDesc, "52045231")
	LabelSmoker:setText(self.ui.m_minDesc, "52045232")
    ButtonSmoker:setText(self.ui.m_pbtnOk, "52045472")
end

function BargainKingGoodsRootView:onExit()
    unregisterScriptObserver(self, "BargainKingGoodsRootView:updateView")
end


function BargainKingGoodsRootView:onCloseButtonClick()
    self:closeSelf()
end

function BargainKingGoodsRootView:initView()
    self.m_control = require("game.FestivalActivities.BargainKing.BargainKingController").getInstance()
    self.m_info = self.m_control:getBargainKingInfo()
    self:updateView()
end

function BargainKingGoodsRootView:updateView()
    local _goods = {}
    if self.m_control then
        _goods = self.m_control:getTempGoodList()       
    end

    local _orginPrice = 0
    local _minPrice = 0
    for k, id in pairs(_goods) do
        local good = nil
        if id ~= "" then
            good = self:getGoodById(id)
        end 

        if good then
            _orginPrice = _orginPrice + good.costPrice
            _minPrice = _minPrice + good.minPrice
        end
    end
    self.ui.m_originPrice:setString(_orginPrice)
    self.ui.m_minPrice:setString(_minPrice)
    TableViewSmoker:refreshTableView(self.ui, "m_tableView", _goods)
end

function BargainKingGoodsRootView:getGoodById(nId)
    local allGoods = {}
    if self.m_info then
        allGoods = self.m_info.allGoods or {}
    end
    
    for k, var in pairs(allGoods) do
        if var.id == nId then
            return var
        end
    end

    return nil
end

function BargainKingGoodsRootView:onBtnOk()
   
    local _bValid, _validArray = self:checkTempArrayValid()
    if not _bValid then
        self:closeSelf()
        return false
    end

    local stallGoodsId = ""
    for k, var in pairs(_validArray) do
        if var ~= "" then             
            if stallGoodsId ~= "" then
                stallGoodsId = stallGoodsId .. ";"
            end
            stallGoodsId = stallGoodsId .. var
        end        
    end
    self.m_control:sendSelectGoodsCmd(stallGoodsId)
    self:closeSelf()
end

-- 检查所选商品是否有效
function BargainKingGoodsRootView:checkTempArrayValid()

    local _tempArray = self.m_control:getTempGoodList()

    local _validArray = {}
    for k, var in pairs(_tempArray) do
        if var ~= "" then             
            table.insert(_validArray, var)
        end        
    end

    if table.isNilOrEmpty(_validArray) then
        --无效
        return false
    end

    local _goods = self.m_control:getGoodIds()
    if #_goods == #_validArray then --判断是否是一样的
        table.sort(_goods, function(a, b) 
            return atoi(a) < atoi(b)
        end)
        table.sort(_validArray, function(a, b) 
            return atoi(a) < atoi(b)
        end)
        for k = 1, #_validArray do
            if _validArray[k] ~= _goods[k] then
                return true, _validArray
            end
        end
        --数组长度相同 内容都找到了 可能 顺序不同 但是内容一样。
        return false
    end
    --数组长度不同 内容肯定不同
    return true, _validArray
end
return BargainKingGoodsRootView