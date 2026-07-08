---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔功能 命令类
---------------------------------------------------------------------------------------------
local FuMoNewCommond = class("FuMoNewCommond")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function FuMoNewCommond:ctor()
    self.mgrIns = FuMoNewMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- reqSkinEffectNew -- 获取新附魔的效果号
-- 协议：           skin.effect_new        新附魔的效果号
---------------------------------------------------------------------------------------------    
function FuMoNewCommond:reqSkinEffectNew()
    local cmd = 'skin.effect_new'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        DressIntroductionController:processFuMoSkills({tbl.new_enchant_skills})
        gNotifierCenter:trigger(Events.OnSkinEffectNewBack, tbl)
    end )
end
---------------------------------------------------------------------------------------------
-- reqSkinEnchantNew -- 请求新附魔升级
-- 协议：           skin.enchant_new        新附魔
---------------------------------------------------------------------------------------------    
function FuMoNewCommond:reqSkinEnchantNew()
    local cmd = 'skin.enchant_new'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseData(tbl)
        gNotifierCenter:trigger(Events.OnSkinEnchantNewBack, tbl)
    end )
end
---------------------------------------------------------------------------------------------
-- reqSkinOneKeyEnchantNew -- 请求新附魔升级
-- 协议：           skin.onekeyenchant_new       新一键附魔
---------------------------------------------------------------------------------------------    
function FuMoNewCommond:reqSkinOneKeyEnchantNew()
    local cmd = 'skin.onekeyenchant_new'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseData(tbl)
        gNotifierCenter:trigger(Events.OnSkinOneKeyEnchantNewBack, tbl)
    end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 解析任务数据
---------------------------------------------------------------------------------------------
function FuMoNewCommond:parseData(data)
    local model = self.mgrIns:getFuMoNewModel()
    model:setAvatarLevel(atoi(data.avatarLevel))
    model:setAvatarMaxExp(atoi(data.avatarMaxExp))
    if data.new_enchant_skills then
        DressIntroductionController:processFuMoSkills({data.new_enchant_skills})
    end
end
---------------------------------------------------------------------------------------------
--  setAvatarDataWithLevel -- 根据level设置附魔等级数据
---------------------------------------------------------------------------------------------
function FuMoNewCommond:setAvatarDataWithLevel(level)
    local xmlData = luaXmlController:getGroupByKey('luaxml_dress_attribute_new')
    for _,v in pairs(xmlData) do
        if v.level == tostring(level) then
            self:parseData({
                avatarLevel = level,
                avatarMaxExp = v.exp
            })
            break
        end
    end
    gNotifierCenter:trigger(Events.OnFumoDataBack)
end
return FuMoNewCommond