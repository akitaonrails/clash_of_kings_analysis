-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能 工具类
local DragonSkillUtils = {}

function DragonSkillUtils.setCircleColorBg(baseNode, quality, size)
    local bg_size = size and size or 70
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", quality)
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, bg_size, true)
    baseNode:addChild(sprBg,-9999)
end

function DragonSkillUtils.getAllOwnDragonSkill()
    local ownSkillData = {}
    local data = DragonController:call("getDragonSkillVector")
    local newDragonSkillList = DragonController:call("getNewDragonSkillList")
    if data == nil or type(data) ~= "table" then
        return
    end
    for k,v in pairs(data) do
        if v ~= nil then
            -- 常用字段缓存下
            local itemId = v:call("getItemId")
            --过滤掉龙炎-秘典
            if atoi(itemId) ~= 4906136 and (atoi(itemId) < 4910252 or atoi(itemId) > 4910257) then
                local skillData = DragonSkillUtils.parseDragonSkillData( v )
                local isNew = false
                if table.findVar(newDragonSkillList,k) ~= nil then
                    isNew = true
                end
                skillData.isNew = isNew
                table.insert(ownSkillData, skillData)
            end
        end
    end
    return ownSkillData
end

function DragonSkillUtils.parseDragonSkillData( skil_info )
    local skillData = {
        skillId = skil_info:call("getUuid"),   --龙技能uuid
        quality = skil_info:call("getQuality"),
        level = skil_info:call("getLevel"),
        itemId = skil_info:call("getItemId"),
        id = skil_info:call("getItemId"),
        strenLevel = skil_info:call("getStrenLevel"),
        isLock = skil_info:call("getLock"),
        ownerId = skil_info:call("getOwnerId"),
        belongId = skil_info:call("getBelongId"),
        advancedLevel = skil_info:call("getAdvancedLevel"),
    }
    return skillData
end

function DragonSkillUtils.checkNewDragonSkill( skill_uuid )
    local newDragonSkillList = DragonController:call("getNewDragonSkillList")
    return table.findVar(newDragonSkillList,skill_uuid) ~= nil
end

-- base_node:父节点、xml_id：龙技能表id、icon_size：图标大小
-- params:
-- {    
--     is_obtain: 是否拥有
--     check_obtain: 检查是否拥有，未拥有则置灰。(数据需提前处理是否拥有 is_obtain)
--     is_bling: 是否拥有光圈特效。
--     bling_scale: 发光特效缩放比
--     beTouch：是否支持点击
-- }
function DragonSkillUtils.createDragonSkillCircleIcon( base_node, xml_id, icon_size, params )
    -- if params and params.is_bling then
    --     local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    --     local plistPath = rootPath .. "skinparticle/"
    --     local tblParticle = {{"4zhounian_1.plist"},{"4zhounian_2.plist"},{"4zhounian_3.plist"},{"4zhounian_4.plist"}}
    --     for k, v in pairs(tblParticle) do
    --         local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
    --         if particle then
    --             particle:setScale(params.bling_scale or 1)
    --             base_node:addChild(particle)
    --         end
    --     end
    -- end

    local quality = atoi(luaXmlController:getPropByIdGroup("dragon_skill", xml_id, "quality"))
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", quality)
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, icon_size, true)
    base_node:addChild(sprBg)

    local picName = luaXmlController:getPropByIdGroup("dragon_skill", xml_id, "icon") .. '.png'
    local spr = utils.getSafeSprite(picName, "dragon_skill_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, icon_size, true)
    if params and params.check_obtain then
        CCCommonUtilsForLua:setSpriteGray(spr, params.is_obtain and params.is_obtain == 0)
    end
    base_node:addChild(spr)

    if params and params.beTouch then
		local touchLayer = cc.Layer:create()
		base_node:addChild(touchLayer)
		touchLayer:setName('touchLayer')
		touchLayer:setContentSize(cc.size(icon_size, icon_size))
		touchLayer:setPosition(cc.p(0-icon_size*0.5, 0-icon_size*0.5))
		local descNode = nil
		local touchBeginFlag = false
		local touchHandle = nil
		local touchPoint = nil
  		touchHandle = function( eventType, x, y, user_data, fromAction )
			if eventType == "began" then
				if base_node:isVisible(true) and touchInside(touchLayer, x, y) then
					touchLayer.x = x
					touchLayer.y = y
					local curView = PopupViewController:call("getCurrentPopupView")
					if curView then
                        local newPos = curView:convertToNodeSpace(cc.p(x, y))
                        local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", xml_id, "name"))
                        local descNumMax = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", xml_id, "desc_num_max")) or 0
                        local descPercent = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", xml_id, "desc_num_percent")) or 0
                        local percentStr = descPercent == 0 and "" or "%"
                        local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(xml_id), "desc_long")
                        local descNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(xml_id), "desc_num")) 
                        local content1 = getLang(desc, string.format("%.2f", descNum)..percentStr)
                        local content2 = descNumMax ~= 0 and "(max"..string.format("%.2f", descNumMax)..percentStr..")" or ""
                        local content = content1..content2						
						if descNode then
							descNode:removeFromParent()
		            		descNode=nil 
						end
					    descNode = CommonItemDescNode:call("create", name, content, false)
						curView:addChild(descNode)
						descNode:setName('pop_descNode')
					    local size = descNode:getContentSize()
					    local winSize = curView:getContentSize()
					    if newPos.x < size.width *0.5+10 then
					    	newPos.x = size.width *0.5+10
				    	elseif newPos.x > winSize.width - size.width *0.5-10 then
				    		newPos.x = winSize.width - size.width *0.5-10
					    end
					    newPos.y = newPos.y + size.height * 0.5
					    if newPos.y > winSize.height - size.height *0.5-10 then
					    	newPos.y = winSize.height - size.height *0.5-10
					    end
					    descNode:setPosition(newPos)
					    if touchLayer.extraTxt then
					    	descNode:call('setExtraText', touchLayer.extraTxt)
					    end
						return true
					end
				end
			elseif eventType == "moved" then
				if descNode and cc.pGetDistance(cc.p(touchLayer.x, touchLayer.y), cc.p(x,y)) > 20 then
					descNode:removeFromParent()
		            descNode=nil 
		        end
			else
				if descNode then
					descNode:removeFromParent()
		            descNode=nil 
				end
			end
		end
		touchLayer:registerScriptTouchHandler(touchHandle)
		touchLayer:setTouchEnabled(true)
		touchLayer:setSwallowsTouches(false)
	end
end

function DragonSkillUtils.checkDragonSkillCanResolve( skill_uuid )
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skill_uuid)
    local isLock = skillInfo:call("getLock")
    local ownerId = skillInfo:call("getOwnerId")
    local belongId = skillInfo:call("getBelongId")
    local itemId = skillInfo:call("getItemId")
    local canResolve = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "canResolve")
    if isLock == 1 or belongId ~= "all" or not string.isNilOrEmpty(ownerId) or canResolve == '0' then
        return false
    end
    return true
end

function DragonSkillUtils.getSkillName(itemId)
    return getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "name"))
end

function DragonSkillUtils.getCurShowValue( skill_uuid )
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skill_uuid)
    local skillLevel = atoi(skillInfo:call("getLevel"))
    local itemId = skillInfo:call("getItemId")
    local maxLevel = atoi(skillInfo:call("getMaxLv"))
    local strenLevel = atoi(skillInfo:call("getStrenLevel"))
    local descNum = DragonController:getDragonSkillDescValue(itemId, skillLevel, true, true)
    local boost_level = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "boost_level")
    local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
    if boost_level ~= "" and skillLevel >= maxLevel then 
        local buffTbl = DragonActiveSkillManager.getInstance():processStrenBuff(itemId) or {}
        if #buffTbl ~= 0 then
            local currentBuff = buffTbl[strenLevel]     
            for k,v in pairs(currentBuff or {}) do
                if k == descDialog then
                    local showPer = string.find(descNum,"%%") and "%" or ""
                    descNum = string.gsub(descNum,"%%","")
                    v = string.gsub(v,"%%","")
                    descNum = tostring(atoi(descNum) + atoi(v)) .. showPer
                end
            end
        end
    end
    return descNum
end

function DragonSkillUtils.getSkillDesc(itemId)
    if string.isNilOrEmpty(itemId) then
        return
    end
    local descNumMax = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemId, "desc_num_max")) or 0
    local descPercent = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemId, "desc_num_percent")) or 0
    local percentStr = descPercent == 0 and "" or "%"
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "desc_long")
    local descNum = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(itemId), "desc_num")) 
    local content1 = DragonController:getDragonSkillDesc(getLang(desc), string.format("%.2f", descNum)..percentStr, itemId)
    local content2 = descNumMax ~= 0 and "(max"..string.format("%.2f", descNumMax)..percentStr..")" or ""
    local content = content1..content2	
    return content
end
--迭代a获得技能品阶背景图
function DragonSkillUtils.setAdvancedLevelBg(bg,advanced_level,size)
    advanced_level = tonumber(advanced_level) or 0
    --迭代advanced_level>1级后命名加后缀
    if advanced_level > 0 then
        local str = advanced_level == 1 and "" or advanced_level
        local bgkuang = "DragonSkill_advancedBg"..str..".png"
        local bgkuangcircle =  "DragonSkill_advancedCircleBg"..str..".png"
        local picName = size and bgkuang or bgkuangcircle
        local sf = CCLoadSprite:call("getSF",picName)
        if not sf then
            CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
        end
        bg:setSpriteFrame(CCLoadSprite:call("getSF",picName))
        if size then
            bg:setPreferredSize(size)
        end
    end
end
--迭代a获得技能品阶固定展示的星星个数
function DragonSkillUtils.getAdvancedLevelUIStar(advanced_level)
    advanced_level = tonumber(advanced_level) or 0
    if advanced_level >= 2  then
        return 5
    end
end
function DragonSkillUtils.setStarPro(strenLevel,boost_level,maxStarNodeNum,parent,clipNode)
    --最大强化等级>最大展示的星星数,星星切割进度
    local starSize= 30
    local height = 30
    local width = starSize * maxStarNodeNum
    if not clipNode then
        clipNode = CCClipNode:call("create", width, height)
	    clipNode  = tolua.cast(clipNode , "cc.Node")
        clipNode:setAnchorPoint(ccp(0,0.5))
        parent:addChild(clipNode)
        clipNode:setPositionX(-starSize/2)
        for i=1,maxStarNodeNum do
            local spr = CCLoadSprite:call("createSprite", "ICON_xingxing01.png") -- Sprite
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 30, true)
            spr:setPosition(ccp(starSize*(i-1)+starSize/2,height/2-2))
            clipNode:addChild(spr)
        end
        --显示粒子
        local particleNode = cc.Node:create()
        for i = 1, 3 do
            local path = string.format("Loading_%d", i)
            local particle = ParticleController:call("createParticle", path)
            particleNode:addChild(particle)
        end
        parent:addChild(particleNode)
        particleNode:setTag(1)
    end
    
    local pro = strenLevel/boost_level
    local proWith = width*pro + 2
    clipNode:setContentSize(cc.size(proWith,height))
    local per = boost_level/maxStarNodeNum
    local particleNode = parent:getChildByTag(1)
    if particleNode then
       local per = boost_level/maxStarNodeNum
       local temp = strenLevel- math.floor(strenLevel / per)*per
       particleNode:setVisible(temp >= 1 and temp < per)
       particleNode:setPositionX(proWith-starSize/2)
    end
    return clipNode
end

function DragonSkillUtils.setProgressTimer(strenLevel,boost_level,maxStarNodeNum,parent)
    local starSize = 30
    local oneStarPro = boost_level / maxStarNodeNum
    local curStarNum = math.floor(strenLevel/oneStarPro)
    local offset_x = starSize * curStarNum
    parent:removeAllChildren()
    if curStarNum > 0 then
        for i = 1, curStarNum do
            local spr = CCLoadSprite:call("createSprite", "DragonSkill_star.png") -- Sprite
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, starSize, true)
            local nodePos = cc.p(starSize*(i-1), 0)
            spr:setPosition(nodePos)
            parent:addChild(spr)
        end
    end
    local proStar = strenLevel - oneStarPro * curStarNum
    if proStar > 0 then
        progressNode = cc.ProgressTimer:create(CCLoadSprite:createSprite("DragonSkill_star.png"))
        progressNode:setMidpoint(cc.p(0.5, 0.5))
        progressNode:setReverseProgress(true)
        progressNode:setAnchorPoint(cc.p(0.5, 0.5))
        progressNode:setScale(0.6)
        local nodePos = cc.p(starSize * curStarNum, 0)
        progressNode:setPosition(nodePos)
        parent:addChild(progressNode)
        offset_x = offset_x + starSize
        local pro = proStar / oneStarPro * 100
        progressNode:setPercentage(pro)
    end
    return offset_x
end

return DragonSkillUtils