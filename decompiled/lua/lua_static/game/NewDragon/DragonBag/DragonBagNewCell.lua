-- @Author:fenghaibin 
-- @Date: 2022-04-14
-- @Description: 新龙背包页面 Cell
local DragonBagNewCell = class("DragonBagNewCell", cc.TableViewCell)

local CELL_NUM = 4
local DragonItemDescWidth = 380
local DragonItemDescHeight = 150
function DragonBagNewCell:ctor(selectEvent)
	utils.getExtendClass( "Template_ui" ):create(self,"DragonBagNewCell.ccbi",0,nil,true,
    {'onClickSelect1','onClickSelect2','onClickSelect3','onClickSelect4','onClickUseBtnClick','onClickFuseBtnClick',
    'onCellCommonBtnClicked','onCellHideBtnClicked'})
    self:initCell(selectEvent)
end

function DragonBagNewCell:initCell(selectEvent)
    self.selectEvent = selectEvent
    self.ui.m_btnSelect1:setSwallowsTouches(false)
    self.ui.m_btnSelect2:setSwallowsTouches(false)
    self.ui.m_btnSelect3:setSwallowsTouches(false)
    self.ui.m_btnSelect4:setSwallowsTouches(false)
    self.ui.m_detailBtn:setVisible(false)
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        for idx = 1, CELL_NUM do
            local spr = self.ui['m_sprNewIcon' .. idx]
            local sprBg = self.ui['m_sprNewIconBg' .. idx]
            local picFrame = utils.getSafeSpriteFrame( "cn_newicon.png", "NewProp_2.png" )
            if picFrame then
                spr:setSpriteFrame(picFrame)
                sprBg:setSpriteFrame(picFrame)
            end
        end
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_FuseBtn, _lang("119028"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, _lang("102137"))
    self.ui.m_pClassifyNode:setVisible(true)

    LuaScriptGuideController:getInstance():addUI("DragonGoods_INF_2", self.ui.m_useBtn)
end

function DragonBagNewCell:refreshCell(info, idx, selectCb)
    if idx == 1 then 
        LuaScriptGuideController:getInstance():addUI("DragonGoods_INF_1", self.ui.m_btnSelect1)
    end
    self.m_info = info
    self.m_idx = idx
    self.selectCb = selectCb
    self.m_itemIdTbl = {'-1','-1','-1','-1'}
    if not table.isNilOrEmpty(info) then
        for i = 1, CELL_NUM do
            local pickNode = self.ui['m_picNode' .. i]
            local numNode = self.ui['m_numLabel' .. i]
            local newBaseNode = self.ui['m_newBaseNode' .. i]
            local pCommonSpr = self.ui['m_pCommonSpr' .. i]
            pCommonSpr:setVisible(false)
            newBaseNode:setVisible(false)
            pickNode:removeAllChildren()
            numNode:setString('')
            local itemId = info[i]
            if itemId ~= '-1' then
                local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
                local itemData = {
                    type = 0,
                    itemId = itemId,
                    num = currComp:getNum(),
                }
                LibaoCommonFunc.createItemInfoShow(itemData,pickNode,90,nil,numNode)
                local newGoodsList = ToolController:call("getInstance"):getProperty("m_newGoodsList")
                if not table.isNilOrEmpty(newGoodsList) then
                    local info = table.findVar(newGoodsList, tonumber(itemId))
                    if info then
                        newBaseNode:setVisible(true)
                    end
                end
                local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
                if tinfo then
                    local userClassifyType = tinfo:getProperty("userClassifyType")
                    pCommonSpr:setVisible(userClassifyType and userClassifyType == 1)
                end
            end
            self.m_itemIdTbl[i] = itemId
        end
    end

    self:onSelect()
end

function DragonBagNewCell:onSelect( )
    local select_node_index = -1
    for i = 1, CELL_NUM  do
        if self.selectCb(self.m_itemIdTbl[i]) then
            select_node_index = i - 1
            break
        end
    end
    self:showDesByIndex(select_node_index)
    self.m_curSelctIdx = select_node_index
end

function DragonBagNewCell:onClickSelect1()
    self:selectNode(1)
end

function DragonBagNewCell:onClickSelect2()
    self:selectNode(2)
end

function DragonBagNewCell:onClickSelect3()
    self:selectNode(3)
end

function DragonBagNewCell:onClickSelect4()
    self:selectNode(4)
end

function DragonBagNewCell:selectNode(item_idx)
    local itemId = self.m_itemIdTbl and self.m_itemIdTbl[item_idx] or '-1'
    if itemId ~= '-1' then
        self.selectEvent:emit({itemId = itemId, groupIdx = self.m_idx})
    end
end

function DragonBagNewCell:showDesByIndex(item_idx)
    self.ui.m_desNode:setVisible(item_idx ~= -1)
    self.ui.m_selectSpr:setVisible(item_idx ~= -1)
    self.ui.m_arrowSpr:setVisible(item_idx ~= -1)
    self.m_curSelectItemId = nil
    if item_idx == -1 then
        self.ui.m_itemsNode:setPositionY(0)
    else
        local selectNode = self.ui['m_itemNode' .. item_idx+1]
        self.ui.m_selectSpr:setPosition(selectNode:getPosition())
        self.ui.m_itemsNode:setPositionY(230)
        self.ui.m_arrowSpr:setPositionX(selectNode:getPositionX())

        local itemId = self.m_info[item_idx+1]
        if itemId and itemId ~= '-1' then
            self.m_curSelectItemId = itemId
            local desc = getLang(CCCommonUtilsForLua:getPropById(itemId, "description"))
            self.ui.m_desLabel:setString(desc)
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
            if tinfo then
                local hideAllBtn = true
                self.ui.m_nameLabel:setString(tinfo:call("getName"))
                local _use = tinfo:getProperty("use")
                local _useall = tinfo:getProperty("useall")
                if _use == 1 or _useall == 1 then
                    self.ui.m_useBtn:setVisible(true)
                    hideAllBtn=false
                else
                    self.ui.m_useBtn:setVisible(false)
                end
                local _type = tinfo:getProperty("type")
				local _type2 = tinfo:getProperty("type2")
                local _para4 = tinfo:getProperty("para4")
                self.ui.m_FuseBtn:setVisible(false)
                self.ui.m_FuseBtn:setPositionY(14)
                if itemId == '211316' or _type == ToolItemType.DragonExp_tType then
                    self.ui.m_useBtn:setVisible(false)
                    hideAllBtn = true
                end
                local canExchange = tinfo:getProperty("item_exchange")
                if canExchange and canExchange == 1 then
                    if _type == 13 then
                        self.ui.m_FuseBtn:setVisible(true)
                    end
                    self.ui.m_useBtn:setVisible(true)
                    hideAllBtn=false
                    CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, _lang("150332"))
                elseif _type == 13 and _type2 == 34 then
                    self.ui.m_FuseBtn:setVisible(true)
                    self.ui.m_useBtn:setVisible(not string.isNilOrEmpty(_para4))
                    local pos_y = string.isNilOrEmpty(_para4) and self.ui.m_useBtn:getPositionY() or 14
                    self.ui.m_FuseBtn:setPositionY(pos_y)
                    hideAllBtn=false
                end
                local d_size_w = hideAllBtn and DragonItemDescWidth+170 or DragonItemDescWidth
                self.ui.m_desLabel:setDimensions(d_size_w, DragonItemDescHeight)

                local userClassifyType = tinfo:getProperty("userClassifyType")
                -- 0：普通，1：常用，2：隐藏
                if userClassifyType==0 then
	                CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCommonBtn, "icon_shoucang_1.png")
                    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pHideBtn, "icon_yincang_1.png")
                    self.ui.m_pCommonBtn:setPositionX(-27)
                    self.ui.m_pCommonBtn:setVisible(true)
                    self.ui.m_pHideBtn:setVisible(true)
                elseif userClassifyType==1 then
                    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCommonBtn, "icon_shoucang_2.png")
                    self.ui.m_pCommonBtn:setPositionX(27)
                    self.ui.m_pCommonBtn:setVisible(true)
                    self.ui.m_pHideBtn:setVisible(false)
                else
                    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pHideBtn, "icon_yincang_2.png")
                    self.ui.m_pCommonBtn:setVisible(false)
                    self.ui.m_pHideBtn:setVisible(true)
                end
            end
        end
    end
end

function DragonBagNewCell:onClickUseBtnClick()
    if string.isNilOrEmpty(self.m_curSelectItemId) then
        return
    end
    local itemId = self.m_curSelectItemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo then
        local _type = tinfo:getProperty("type")
        local _type2 = tinfo:getProperty("type2")
        local canExchange = tinfo:getProperty("item_exchange")
        local _useall = tinfo:getProperty("useall")
        if canExchange and canExchange == 1 then
            local lua_path = "game.store.BagExchangeView"
            package.loaded[lua_path] = nil
            require(lua_path)
            PopupViewController:addPopupInView(BagExchangeView:create(itemId))

    dump("dfasdfadsfadsfafdsf1111")
        elseif _useall == 1 and tinfo:call("getCNT") > 0 then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("ToolNumSelectView"), "name")
            dict:setObject(CCString:create(tostring(itemId)), "itemId")
            dict:setObject(CCString:create(tostring(0)), "opFrom")
            dict:setObject(CCString:create(""), "targetId")
            LuaController:call("openPopViewInLua", dict)
            dump("dfasdfadsfadsfafdsf1222222")
        else
    		local function callback()
                ToolController:call("useTool", atoi(itemId), 1, true)
            end
            local itemName = tinfo:call("getName")
            YesNoDialog:call("show", getLang("104955", itemName), cc.CallFunc:create(callback))
            dump("dfasdfadsfadsfafdsf333333")
        end
    end
end

function DragonBagNewCell:onClickFuseBtnClick()
    dump("dfasdfadsfadsfafdsf")
    if string.isNilOrEmpty(self.m_curSelectItemId) then
        return
    end
    local itemId = self.m_curSelectItemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("ComposeView"), "name")
        dict:setObject(CCString:create(tostring(itemId)), "itemId")
        LuaController:call("openPopViewInLua", dict)
    end
end

function DragonBagNewCell:onCellCommonBtnClicked()
    if string.isNilOrEmpty(self.m_curSelectItemId) then
        return
    end
    local itemId = self.m_curSelectItemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo then
        local userClassifyType = tinfo:getProperty("userClassifyType")
        local pCommonSpr = self.ui['m_pCommonSpr' .. self.m_curSelctIdx+1]
        if userClassifyType and userClassifyType == 1 then
            ToolController:call("toolUserClassifyTypeChange", tonumber(itemId), 1, 0)
            pCommonSpr:setVisible(false)
            CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCommonBtn, "icon_shoucang_1.png")
            self.ui.m_pCommonBtn:setVisible(true)
            self.ui.m_pHideBtn:setVisible(true)
            self.ui.m_pCommonBtn:setPositionX(-27)
        else
            ToolController:call("toolUserClassifyTypeChange", tonumber(itemId), 0, 1)
            pCommonSpr:setVisible(true)
            CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pCommonBtn, "icon_shoucang_2.png")
            self.ui.m_pCommonBtn:setVisible(true)
            self.ui.m_pHideBtn:setVisible(false)
            self.ui.m_pCommonBtn:setPositionX(27)
        end
    end
end

function DragonBagNewCell:onCellHideBtnClicked()
    if string.isNilOrEmpty(self.m_curSelectItemId) then
        return
    end
    local itemId = self.m_curSelectItemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo then
        local userClassifyType = tinfo:getProperty("userClassifyType")
        if userClassifyType and userClassifyType == 2 then
            ToolController:call("toolUserClassifyTypeChange", tonumber(itemId), 2, 0)
            CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pHideBtn, "icon_yincang_1.png")
            self.ui.m_pCommonBtn:setVisible(true)
            self.ui.m_pHideBtn:setVisible(true)
        else
            ToolController:call("toolUserClassifyTypeChange", tonumber(itemId), 0, 2)
            CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_pHideBtn, "icon_yincang_2.png")
            self.ui.m_pCommonBtn:setVisible(false)
            self.ui.m_pHideBtn:setVisible(true)
        end
    end
end

return DragonBagNewCell
