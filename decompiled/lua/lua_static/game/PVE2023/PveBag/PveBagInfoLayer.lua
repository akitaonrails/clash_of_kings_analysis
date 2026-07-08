---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 背包 信息详情视图类
---------------------------------------------------------------------------------------------
local PveBagInfoLayer = class("PveBagInfoLayer", cc.Layer)
local PveBagItemLimitHandler = Drequire("game.PVE2023.PveBag.PveBagItemLimitHandler")
local PVEBagCtl =  require("game.PVE2023.PveBag.PVEBagCtl").getInstance()
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBagInfoLayer:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"PveBagInfoLayer.ccbi",0,nil,true,{
        "onClickUseTool","onClickLock","onClickDiscard","onClickDetail"
    })
	self:initView(params)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveBagInfoLayer:initView(itemData)
    self.m_data = itemData
    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemData.itemId), "name"))
    self.ui.m_nameTxt:setString(nameStr)
    local desStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemData.itemId), "description"))
    self.ui.m_desTxt:setString(desStr)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUse, getLang("134120"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDiscard, getLang("52630276"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDetail, getLang("102271"))
    --信息道具 不可锁定 不可丢弃
    local isInfoItem = CCCommonUtilsForLua:call("getPropById", tostring(itemData.itemId), "type") == "97"
    local para2 = CCCommonUtilsForLua:call("getPropById", tostring( itemData.itemId), "para2")
    self.ui.m_btnDetail:setVisible(isInfoItem and para2 ~= "")
    self.ui.m_btnDiscard:setVisible(not isInfoItem)
    self.ui.m_btnDiscard:setPositionX(190)
  

    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemData.itemId))
    if tinfo then
        local _useall = tinfo:getProperty("useall")
        local _use = tinfo:getProperty("use")
        if _useall == 1 or _use == 1 then
            self.ui.m_btnUse:setVisible(true)
            self.ui.m_btnDiscard:setPositionX(60)
        end
    end
    self.ui.m_nodeLock:setVisible(not isInfoItem and itemData.parentIns.lockData ~= nil)
    if itemData.parentIns.lockData then
        self.islock = itemData.parentIns.lockData.lockItem and itemData.parentIns.lockData.lockItem[tostring(itemData.itemId)] == true
        self.ui.m_sprLock:setVisible(self.islock == true)
        self.ui.m_sprUnlock:setVisible(self.islock == false)
       
    end
    local limitTime = tonumber(tinfo:getProperty("limitTime"))
    if limitTime > 0 then
        utils.attachCDForLabel( self.ui.m_lbTime, limitTime,nil,nil,nil,"138106")
    end
    self.ui.m_sprTime:setVisible(limitTime > 0)
end
---------------------------------------------------------------------------------------------
-- onClickUseTool -- 点击使用按钮
---------------------------------------------------------------------------------------------
function PveBagInfoLayer:onClickUseTool()
    local itemId = self.m_data.itemId
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    local canExchange = tinfo:getProperty("item_exchange")
    local _useall = tinfo:getProperty("useall")
    local itemType = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "type")
    if PveBagItemLimitHandler[itemType] ~= nil then
        local paraNum = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "para1"))
        local maxNum = 1
        if paraNum then
            local limitNum = PveBagItemLimitHandler[itemType]()
            maxNum = math.ceil(limitNum / paraNum) 
            local haveNum = tinfo:call("getCNT")
            maxNum = maxNum > haveNum and haveNum or maxNum
        end
        local viewClass = Drequire("game.CommonPopup.ToolNumSelectView")
        local selectView = viewClass:create(itemId, maxNum, 0, ToolType.PveTools)
        PopupViewController:addPopupView(selectView)
    elseif canExchange and canExchange == 1 then
        local lua_path = "game.store.BagExchangeView"
        package.loaded[lua_path] = nil
        require(lua_path)
        PopupViewController:addPopupInView(BagExchangeView:create(itemId))
    elseif _useall == 1 and tinfo:call("getCNT") > 0 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("ToolNumSelectView"), "name")
        dict:setObject(CCString:create(tostring(itemId)), "itemId")
        dict:setObject(CCString:create(tostring(0)), "opFrom")
        dict:setObject(CCString:create(""), "targetId")
        LuaController:call("openPopViewInLua", dict)
    else
        local function callback()
            ToolController:call("useTool", atoi(itemId), 1, true)
        end
        local itemName = tinfo:call("getName")
        YesNoDialog:call("show", getLang("104955", itemName), cc.CallFunc:create(callback))
    end
end

--信息道具 详情
function PveBagInfoLayer:onClickDetail()
    PVEBagCtl:reqRead(self.m_data.itemId)
    local para1 = CCCommonUtilsForLua:call("getPropById", tostring( self.m_data.itemId), "para1")
    local para2 = CCCommonUtilsForLua:call("getPropById", tostring( self.m_data.itemId), "para2")
    local  desc = para2 ~= "" and getLang(para2) or ""
    local nameStr = para1 ~= "" and getLang(para1) or ""
    local param = {ccbi = "PVEBagTipView",title = nameStr,textColor = ccc3(62,51,35)}
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(desc,param)
	PopupViewController:addPopupView(view)
end
--丢弃
function PveBagInfoLayer:onClickDiscard()
   local function doDiscard()
         PVEBagCtl:reqDiscard(self.m_data.itemId)
    end
    local warningTips = getLang('52630277')
    YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doDiscard), getLang("confirm"), nil, getLang("cancel_btn_label"))
end
function PveBagInfoLayer:onClickLock()
    local itemId = tostring(self.m_data.itemId)
    if self.islock then
        PVEBagCtl:reqUnLock(itemId)
    else
       local lockData =  self.m_data.parentIns.lockData
       local count = 0
       for k,v in pairs(lockData.lockItem) do
           if getToolCount(k) > 0 and v then
              count = count + 1
           end
       end
       local maxLockNum = tonumber(lockData.bagLockLimit)
       if count == maxLockNum then
           CCCommonUtilsForLua:call("flyHint", "", "", _lang("52631181"))
          return
       end
        PVEBagCtl:reqLock(itemId)
    end
end

return PveBagInfoLayer