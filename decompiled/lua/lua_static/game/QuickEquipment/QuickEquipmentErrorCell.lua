--[[
	一键切换错误单元格
	2018.6.14	Awen
]]


local QuickEquipmentErrorCell = class("QuickEquipmentErrorCell", function()
    return cc.Layer:create()
end)
QuickEquipmentErrorCell.__index = QuickEquipmentErrorCell

function QuickEquipmentErrorCell:create(idx)
    Dprint('QuickEquipmentErrorCell:create', idx)
    local ret = QuickEquipmentErrorCell.new()
    Drequire("game.QuickEquipment.QuickEquipmentErrorCell_ui"):create(ret, 0)
    return ret
end

function QuickEquipmentErrorCell:refreshCell(info , idx)
	Dprint('QuickEquipmentErrorCell:refreshCell. idx='..idx)

    if info.equipId then
    	-- 头像
    	self.ui.m_heroNode:removeAllChildren()
        self.ui.m_heroNode:setVisible(true)
    	local _actorId = info.generalid
    	local _headIcon = nil
    	local _headBg = nil
    	if _actorId==SettingListPlayerId then 	--领主
    		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_bai.png")

            local _info = GlobalData:call("shared"):getProperty("playerInfo")
            _headIcon = CCLoadSprite:createSprite(_info:call("getPic"), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    	else	--英雄
    		local _heroInfo = HeroManager.getHeroInfoById(_actorId)
            if _heroInfo then
            	local _type = tonumber(_heroInfo.type or 0)
            	--012345，白橙绿蓝紫金
            	if _type==0 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_bai.png")
            	elseif _type==1 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_cheng.png")
            	elseif _type==2 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_lv.png")
            	elseif _type==3 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_lan.png")
            	elseif _type==4 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_zi.png")
            	elseif _type==5 then
            		_headBg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_huang.png")
            	end
            end

    		_headIcon = HeroManager.createHeroHead(_actorId)
    	end

    	if _headBg then
    		_headBg:setScale(0.5)
    		self.ui.m_heroNode:addChild(_headBg)
    	end
    	if _headIcon then
    		_headIcon:setScale(30 /_headIcon:getContentSize().width)
    		_headIcon:setAnchorPoint(cc.p(0.5, 0.5))
    		self.ui.m_heroNode:addChild(_headIcon)
    	end

    	-- 装备&龙语
    	self.ui.m_equipNode:removeAllChildren()
    	local _equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(info.equipId))
    	if _equipInfo then     -- 装备
            local _equipId = _equipInfo:call("getEquipId")
            local _quality = _equipInfo:call("getColor")
            
            -- 装备图标背景
            local _bgPic = CCCommonUtilsForLua:call("getToolBgByColor", _quality)
            local _bgSpr = CCLoadSprite:call("createSprite", _bgPic)
            CCCommonUtilsForLua:call("setSpriteMaxSize", _bgSpr, 90, true)
            self.ui.m_equipNode:addChild(_bgSpr)
            
            -- 装备图标
            local _pic = CCCommonUtilsForLua:call("getIcon", tostring(_equipId))
            local _spr = CCLoadSprite:call("createSprite", _pic, 4)
            CCCommonUtilsForLua:call("setSpriteMaxSize", _spr, 90, true)
            self.ui.m_equipNode:addChild(_spr)

            -- 装备图标上颜色框
            local bgKuangPic = ""
            if _quality == 0 then
                bgKuangPic = "icon_kuang_bai.png"
            elseif _quality == 1 then
                bgKuangPic = "icon_kuang_lv.png"
            elseif _quality == 2 then
                bgKuangPic = "icon_kuang_lan.png"
            elseif _quality == 3 then
                bgKuangPic = "icon_kuang_zi.png"
            elseif _quality == 4 then
                bgKuangPic = "icon_kuang_cheng.png"
            elseif _quality == 5 then
                bgKuangPic = "icon_kuang_jin.png"
            end
            if bgKuangPic ~= "" then
                local kuangSpr = CCLoadSprite:call("createSprite", bgKuangPic)
                self.ui.m_equipNode:addChild(kuangSpr)
            end

            -- 装备等级
            self.ui.m_equipLvBg:setVisible(true)
            self.ui.m_equipLv:setString("Lv.".._equipInfo:call("getLevel"))

            -- 装备套装粒子
            -- if CCCommonUtilsForLua:call("isFunOpenByKey", "suit") and _equipInfo:call("isSuitEquip") then
            --     local _suitPar = "LordSuitO_"
            --     if _quality == 5 then
            --         _suitPar = "LordSuitY_"
            --     end

            --     for i=0,2 do
            --         local _particle = ParticleController:call("createParticle", _suitPar..tostring(i))
            --         _particle:setScale(1.3)
            --         self.ui.m_equipNode:addChild(_particle, -1)
            --     end
            -- end
        else -- 龙语
            local _arrayStr = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_words", tostring(info.equipId), "activate_array")
            if _arrayStr then
                local _array = string.split(_arrayStr, ';')
                if _array then
                    local _iconStr = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", _array[#_array], "icon")
                    _iconStr = _iconStr.."_a.png"
                    local _iconPic = CCLoadSprite:call("createSprite", _iconStr)
                    if _iconPic then
                        self.ui.m_equipNode:addChild(_iconPic)
                    end
                    local _nameId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_words", tostring(info.equipId), "name")
                    if _nameId then
                        self.ui.m_equipLvBg:setVisible(true)
                        self.ui.m_equipLv:setString(getLang(_nameId))
                    end
                end
            end
    	end
    else
        self.ui.m_heroNode:setVisible(false)
        self.ui.m_equipLvBg:setVisible(false)
        -- 头像
        self.ui.m_heroNode:removeAllChildren()
        local _actorId = info.generalid
        local _headIcon = nil
        local _headBg = nil
        if _actorId==SettingListPlayerId then   --领主
            local _info = GlobalData:call("shared"):getProperty("playerInfo")
            _headIcon = CCLoadSprite:createSprite(_info:call("getPic"), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        else    --英雄
            local _heroInfo = HeroManager.getHeroInfoById(_actorId)
            if _heroInfo then
                local _type = tonumber(_heroInfo.type or 0)
                --012345，白橙绿蓝紫金
                if _type==0 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_bai.png")
                elseif _type==1 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_cheng.png")
                elseif _type==2 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_lv.png")
                elseif _type==3 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_lan.png")
                elseif _type==4 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_zi.png")
                elseif _type==5 then
                    _headBg = CCLoadSprite:createSprite("BG_zhuangbeikuang_jin.png")
                end
            end

            _headIcon = HeroManager.createHeroHead(_actorId)
        end

        self.ui.m_equipNode:removeAllChildren()
        if _headBg then
            self.ui.m_equipNode:addChild(_headBg)
        end
        if _headIcon then
            _headIcon:setScale(90 /_headIcon:getContentSize().height)
            _headIcon:setAnchorPoint(cc.p(0.5, 0.5))
            self.ui.m_equipNode:addChild(_headIcon)
        end
    end

    --  <100,都是装备切换;  100-200，都是龙韵    200-300都是天赋切换
	-- r|errorType|int|失败类型:1,部件丢失;2,无法卸除;3,无法穿戴;4,英雄出征;101,不能切换龙韵石;201,当前天赋配置比预设里面的，要好。无需更换;202,预设错误;203,点数不足
    local _reason = tonumber(info.errorType)
	if _reason==1 then
		self.ui.m_reasonLabel:setString(getLang('173116'))		-- 173116=部件丢失
    elseif _reason==2 then
        self.ui.m_reasonLabel:setString(getLang('173117'))      -- 173117=无法卸除
    elseif _reason==3 then
		self.ui.m_reasonLabel:setString(getLang('173118'))		-- 173118=无法穿戴
    elseif _reason==4 then
        self.ui.m_reasonLabel:setString(getLang('173134'))      -- 173134=出征状态无法切换

    elseif _reason==101 then
        self.ui.m_reasonLabel:setString(getLang('173135'))      -- 173135=无法切换龙韵石

    elseif _reason==201 then
        self.ui.m_reasonLabel:setString(getLang('173127'))      -- 173127=配置异常
    elseif _reason==202 then
        self.ui.m_reasonLabel:setString(getLang('173127'))      -- 173127=配置异常
    elseif _reason==203 then
        self.ui.m_reasonLabel:setString(getLang('173126'))      -- 173126=点数不足

    else
        self.ui.m_reasonLabel:setString('error...')
	end

end


return QuickEquipmentErrorCell