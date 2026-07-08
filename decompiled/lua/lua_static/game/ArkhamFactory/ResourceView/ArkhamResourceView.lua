--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                     阿卡姆 资源箱子面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamResourceView = class("ArkhamResourceView",
function()
    return PopupBaseView:create()
end
)

--[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *                                                                                             *
 *=============================================================================================]]
 function ArkhamResourceView:create(resType, areaId)
    local view = ArkhamResourceView.new()
    Drequire("game.ArkhamFactory.ResourceView.ArkhamResourceView_ui"):create(view, 0)
    if view:initView(resType, areaId) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
* PARMA:                                                                                      *
*       resType : 进来默认显示的 资源类型                                                         *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:initView(resType, areaId)
    self.areaId = areaId
    self:setTitleName(getLang("672461")) --672461=炼金资源

    self:initResourceListData()
    self:initTypeSwitchMenu()
    
    local viewSize = self:getContentSize()
    self.ui.m_list:setViewSize(cc.size(640, viewSize.height-280))

    if resType == nil then 
        self.curResType = self.types[1]
    else
        self.curResType = resType
    end

    self:updateData()

    return true
end

--[[********************************************************************************************
* checkItemIsJump -- 判定一个itemId是否可以通过礼包箱子购买                                         *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:checkItemIsJump(itemId)
    if self.staffData == nil then 
        self.staffData = CCCommonUtilsForLua:getGroupByKey("staff_get")
    end

    for k,v in pairs(self.staffData) do
        if v.item_id == nil then 
            dump(v,"nil id tempData")
        end
        if v.item_id ~= nil and string.find(v.item_id, itemId) ~= nil then
    		return true
    	end
  	end

	return false 
end

--[[********************************************************************************************
 * checkUserHasResourceByType -- 检查玩家资源数据中是否包含指定的类型                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type : 要查询的资源类型                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamResourceView:checkUserHasResourceByType(type)
    local res = ArkhamFactoryController:getResourceDataByAreaId(self.areaId)
    if res == nil then
        return false
    end
    
    for _, v in pairs(res) do
        if v.resourceType == type then 
            return true
        end
    end
    return false
end

--[[********************************************************************************************
* initResourceListData -- 创建资源列表数据                                                       *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:initResourceListData()
    self.resDic = {}
    self.types = {}
    local config = luaXmlController:getGroupByKey("luaxml_arkham_resource_box_show")

    for _, v in pairs(config) do
        local userHas = self:checkUserHasResourceByType(v.type)
        if v.show == "1" and userHas then 
            if self.resDic[v.type] == nil then 
                self.resDic[v.type] = {}
            end
            local d = {}
            d.itemId = v.itemid
            d.isJump = self:checkItemIsJump(v.itemid)
            table.insert(self.resDic[v.type], d)
        end
    end

    for key, _ in pairs(self.resDic) do
        table.insert(self.types, key)
    end
    self.types = ArkhamFactoryController:getAreaResourceOrder(self.areaId,self.types)
    -- table.sort(self.types, function(a, b) return atoi(a) < atoi(b) end)
end

--[[********************************************************************************************
* initTypeSwitchMenu -- 创建顶部资源类型切换按钮组                                                 *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:initTypeSwitchMenu()
    self.switchBtns = {}
    local width = 640/#self.types
    local num = 0
    for _, v in pairs(self.types) do
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "Common666_butten_lanyeqian_xiao.png"))
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_lanyeqian_xiao.png"), CCControlStateHighlighted)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Common666_butten_chengyeqian_xiao.png"), CCControlStateDisabled)
        btn:addHandleOfControlEvent(function(data) self:swithBtnClick(data) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:setTag(tonumber(v))
        self.switchBtns[v] = {}
        self.switchBtns[v].btn = btn
        btn:setPositionX( width/2 + num*width )
        btn:setPreferredSize(cc.size(width, 62))
        self.ui.m_switchNode:addChild(btn)
        num = num + 1

        local icon = CCLoadSprite:call("createSprite",  ArkhamFactoryController:getResourceIconByType(v)..".png")
        local curWidth = icon:getContentSize().width
        icon:setScale(40/curWidth)
        icon:setPositionX(42)
        icon:setPositionY(32)
        btn:addChild(icon)
        self.switchBtns[v].icon = icon

        local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
        numLabel:setColor(cc.c3b(255, 255, 255))
        numLabel:setAnchorPoint(cc.p(0.5, 0.5))
        numLabel:setPositionX(width/2+10)
        numLabel:setPositionY(32)
        numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        numLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
        btn:addChild(numLabel)
        self.switchBtns[v].numLabel = numLabel
    end
end

--[[********************************************************************************************
* updateTypeSwitchMenu -- 更新顶部资源的数量值                                                   *
*                         无须单独调用， 在 updateData 中会调用此更新                              *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:updateTypeSwitchMenu()
    for k, v in pairs(self.switchBtns) do
        local num = ArkhamFactoryController:getResourceNumByType(k)
        v.numLabel:setString(CC_ITOA_K(num))
    end
end

--[[********************************************************************************************
* updateData -- 更新页面整体数据                                                                 *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:updateData()
    self:updateTypeSwitchMenu()

    local data = ArkhamFactoryController:getResourceByType(tostring(self.curResType))
    self.ui.m_des:setString(getLang("672462", CC_CMDITOA(tonumber(data.resourceValue)).."/"..CC_CMDITOA(tonumber(data.limit)))) --672462=仓库容量:{0}
    
    if data.resourceCreateEffectId ~= nil then 
        local effectDes = DataController.LuaEffectController:getEffectDescStr(data.resourceCreateEffectId)
        self.ui.m_desEffect:setString(getLang(effectDes) .. ":" .. data.resourceCreateEffect .. "/5mins")
    end
    
    local scale = tonumber(data.resourceValue) / tonumber(data.limit)
    if scale > 1 then 
        scale = 1
    end
    self.ui.m_resProgress:setScaleX(scale)

    for _, v in pairs( self.switchBtns) do
        v.btn:setEnabled(true)
    end
    self.switchBtns[tostring(self.curResType)].btn:setEnabled(false)
    self:updateDataEndWithList()
end

--[[********************************************************************************************
* updateDataEndWithList -- 宝箱列表数据刷新，单独拿出来处理，逻辑可能比较麻烦                          *
*                          不需要单独调用，在 updateData 之后会调用此更新                           *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:updateDataEndWithList()
    local datas = {}
    for _, v in pairs(self.resDic[tostring(self.curResType)]) do
        -- if not v.isJump then 
        --     local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
        --     local cnt = toolInfo:call("getCNT")
        --     if cnt > 0 then 
        --         table.insert(datas, v)
        --     end
        -- else
        --     table.insert(datas, v)
        -- end
        table.insert(datas, v)
    end

    table.sort(datas, function(a, b) return atoi(a.itemId) < atoi(b.itemId) end)
    self.ui:setTableViewDataSource("m_list", datas)
end

--[[********************************************************************************************
* swithBtnClick -- 资源类型切换按钮点击函数                                                       *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:swithBtnClick(data)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.curResType = tostring(data:getTag())
    self:updateData()
end

--[[********************************************************************************************
* onEnter -- onEnter生命周期                                                                    *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:onEnter()
    registerScriptObserver(self, self.updateData, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.updateData, "ArkhanResourceChange")
    registerScriptObserver(self, self.refreshResource, MSG_REFREASH_TOOL_DATA)
end

--[[********************************************************************************************
* onExit -- onExit生命周期                                                                      *
*                                                                                             *
*=============================================================================================]]
function ArkhamResourceView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, "ArkhanResourceChange")
end

function ArkhamResourceView:refreshResource()
    ArkhamFactoryController:ReqUpdateAreaEffectWitchCallback(self.areaId, function ()
        self:updateData()
    end)
end


return ArkhamResourceView