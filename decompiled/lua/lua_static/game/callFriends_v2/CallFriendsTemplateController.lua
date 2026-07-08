--@Description: 召回活动各个子界面控制模版类
--@Author: HanXiaoQiang
--@Date: 2020-04-21 15:34:49
--@LastEditTime: 2020-04-21 15:34:56
--@LastEditors: HanXiaoQiang
local CallFriendsTemplateController = class("CallFriendsTemplateController")
function CallFriendsTemplateController:ctor( )
    CC_SYNTHESIZE(self, "_index", "Index", 0)       --用于在列表中的序号
    CC_SYNTHESIZE(self,"_type","ObjType",nil)       --类型
    CC_SYNTHESIZE(self,"_id","ObjId","")            --id
    CC_SYNTHESIZE(self,"_titleName","ObjName","")   --标题
    CC_SYNTHESIZE(self,"_iconName","IconName","")   --icon   
    CC_SYNTHESIZE(self,"_order","Order",0)          --排序  
    CC_SYNTHESIZE(self,"_redNum","RedDotNum",0)     --小红点     
    CC_SYNTHESIZE(self,"_funOnKey","FunOnKey","")   --开关名称  
    CC_SYNTHESIZE(self,"_para1","Para1","")         --para1
    CC_SYNTHESIZE(self,"_para2","Para2","")         --para2
    CC_SYNTHESIZE(self,"_banner","Banner","")       --广告图
    CC_SYNTHESIZE(self,"_selectState","SelectState",false)--是否被选定

    self._isOpen = false --开关
end

--解析xml配置
function CallFriendsTemplateController:parseData(data)
    if data._index then
        self:setIndex(data._index)
    end

    if data.title then
        self:setObjName(getLang(data.title))
    end

    if data.icon then
        self:setIconName(data.icon..".png")
    end

    if data.order then
        self:setOrder(atoi(data.order))
    end

    if data.fun_on then
        self:setFunOnKey(data.fun_on)
        self._isOpen = data.fun_on ~= "" and CCCommonUtilsForLua:isFunOpenByKey(data.fun_on)    
    end

    if data.type then
        self:setObjType(tonumber(data.type))
    end

    if data.id then
        self:setObjId(data.id)
    end

    if data.para1 then
        self:setPara1(data.para1)
    end

    if data.para2 then
        self:setPara2(data.para2)
    end

    if data.banner then
        self:setBanner(data.banner..".png")
    end
end

--获取icon图片精灵
function CallFriendsTemplateController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "callFriends_v2_face")
    local spr = utils.getSafeSprite(self:getIconName(),"monthcard_icon.png")
    CCCommonUtilsForLua:setSpriteMaxSize(spr,90)
    return spr
end

--打开界面
function CallFriendsTemplateController:createView( viewSize )
    --overwrite
end

--检查是否开启
function CallFriendsTemplateController:checkOpen()
    --overwrite
    return self._isOpen
end

--通知更新小红点
function CallFriendsTemplateController:notifyUpdateRedNum( )
    if self:getObjType() then
        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self:getObjType()),"type")
        CCSafeNotificationCenter:postNotification(CALL_FRIENDS_MAIN_NOTIFI.UPDATE_RED, dict) 
    end
end

--清理数据
function CallFriendsTemplateController:purge()
    self._isOpen = false
    self:setIndex(0)
    self:setObjName("")
    self:setIconName("")
    self:setOrder(0)
    self:setRedDotNum(0) 
    self:setFunOnKey("")       
    self:setObjType(nil)
    self:setSelectState(false)
    self:setObjId("")
    self:setPara1("")
    self:setPara2("")
    self:setBanner("")
end

return CallFriendsTemplateController

