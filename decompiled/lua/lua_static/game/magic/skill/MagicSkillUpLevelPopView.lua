local MagicManager = require("game.magic.MagicManager")

MagicSkillUpLevelPopView = class("MagicSkillUpLevelPopView", function()
    return PopupBaseView:create()
end)
MagicSkillUpLevelPopView.__index = MagicSkillUpLevelPopView

local MagicSkillIconBgTag = {
    [1] = "skillIconBg_lv.png", --lv
    [2] = "skillIconBg_lan.png", --lan
    [3] = "skillIconBg_zi.png", --zi
    [4] = "skillIconBg_cheng.png", --cheng
    [5] = "skillIconBg_huang.png", --huang
}
------------------------------------------ MagicSkillUpLevelPopView：主界面 Start --------------------------------------------
function MagicSkillUpLevelPopView:create(skillId)
    local view = MagicSkillUpLevelPopView.new()
    Drequire("game.magic.skill.MagicSkillUpLevelPopView_ui"):create(view, 0)
    if view:initView(skillId) == false then
        return nil
    end
    return view
end

function MagicSkillUpLevelPopView:initView(skillId)
    Dprint("MagicSkillUpLevelPopView:initView")
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_skillId = skillId
    self.ui.m_titleLabel:setString(getLang("176467"))

    --name
    local nametxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name")
    self.ui.txt_name1:setString(getLang(nametxt))
    self.ui.txt_name2:setString(getLang(nametxt))

    --icon
    local iconTxt = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "icon") .. ".png"
    local frame = CCLoadSprite:call("getSF", iconTxt)
    if frame then
        self.ui.m_iconSprite1:setSpriteFrame(frame)
        self.ui.m_iconSprite2:setSpriteFrame(frame)
    end

    --技能背景读取动态资源
    local iconColor = CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "color")
    local iconPicName = MagicSkillIconBgTag[tonumber(iconColor)]
    local frame = CCLoadSprite:call("getSF", iconPicName)
    if frame then
        self.ui.img_skillIconBg1:setSpriteFrame(frame)
        self.ui.img_skillIconBg2:setSpriteFrame(frame)
    end
    
    self:refreshSkillView()
    return true
end

-- 刷新界面
function MagicSkillUpLevelPopView:refreshSkillView()
    self.ui.m_nowButton:setEnabled(true)
    self.m_info = MagicManager.m_skillTbl[self.m_skillId]

    --button
    self.ui.txt_buttonContent:setString(getLang("176467"))
    
    --pro
    local nowLevelId = tonumber(self.m_skillId) + tonumber(self.m_info.level)
    local exp = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nowLevelId), "exp"))
    if exp <= 0 then
        --除0检验
        return
    end

    --content
    local tempSkillTbl = string.split(self.m_info.allSkillValue, "|")
    local cellContentTbl = {}
    local allSkillTbl = {}
    for k,v in pairs(tempSkillTbl) do
        -- "1011;0.8"
        local tempTbl = string.split(v, ";")
        allSkillTbl[tempTbl[1]] = tempTbl[2]
    end
    

    --显示最大等级、星级
    if MagicManager.m_magic_skill and MagicManager.m_magic_skill.k10 and MagicManager.m_magic_skill.k11 then
        local maxTbl = string.split(MagicManager.m_magic_skill.k10, "|")
        if maxTbl and #maxTbl == 2 then
            if tonumber(self.m_info.level) >= tonumber(maxTbl[1])
            and self:isAwakenLevelMax() then
                --已达到最大等级 按钮不可用
                self.ui.txt_buttonContent:setString(getLang("176467").. "(max)")
                self.ui.m_nowButton:setEnabled(false)

                self.ui.node_left:setPositionX(0)
                self.ui.node_right:setVisible(false)
                self.ui.img_arrow:setVisible(false)

                --进度条
                self.ui.txt_proNum:setString(exp .. " / " .. exp)
                local expScale = 1
                self.ui.dy_expBar:setScaleX(expScale)

                --content 2
                for k,v in pairs(allSkillTbl) do
                    if MagicManager.m_effectDetailDesTbl[k] then
                        local effect1 = allSkillTbl[MagicManager.m_effectDetailDesTbl[k].effectTbl[1]]
                        local effect2 = allSkillTbl[MagicManager.m_effectDetailDesTbl[k].effectTbl[2]]
                        local effectValue = 0
                        if effect2 then
                            effectValue = math.max(tonumber(effect1), tonumber(effect2)) 
                        else
                            effectValue = tonumber(effect1)
                        end
                        effectValue = string.format('%.1f',effectValue)
                        local oneCellContentTbl = {}
                        table.insert(oneCellContentTbl, MagicManager.m_effectDetailDesTbl[k].description)
                        if tonumber(MagicManager.m_effectDetailDesTbl[k].type) == 1 then
                            table.insert(oneCellContentTbl, effectValue .. "%")
                        else
                            table.insert(oneCellContentTbl, effectValue)
                        end
                        dump(oneCellContentTbl, "oneCellContentTbloneCellContentTbl")
                        table.insert(cellContentTbl, oneCellContentTbl)
                    end
                end
                self.ui:setTableViewDataSource('tbl_skill', cellContentTbl)

            else
                -- 进度条
                self.ui.txt_proNum:setString(self.m_info.exp .. " / " .. exp)
                local expScale = tonumber(self.m_info.exp) / exp
                expScale = math.min(1,expScale)
                self.ui.dy_expBar:setScaleX(expScale)

                --content 2
                --effect_id="1011;1012|1037;1038" description="113808|113818" type="1" 
                local nextLevelId = tonumber(self.m_skillId) + tonumber(self.m_info.level) + 1
                local desContent = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nextLevelId), "description")
                local descTbl = string.split(desContent, "|")

                local effectstr = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nextLevelId), "effect_id")
                local effectTbl = string.split(effectstr, "|")
                
                local contentType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nextLevelId), "type"))

                local effectAddStr = CCCommonUtilsForLua:getPropByIdGroup("magic_level", tostring(nextLevelId), "value")
                local effectAddTbl = string.split(effectAddStr, "|")
                local cellContentTbl = {}
                for i=1,#descTbl do
                    local oneCellContentTbl = {}
                    table.insert(oneCellContentTbl, descTbl[i])
                    local effect1 = 0
                    local effect2 = 0
                    local effectValue = 0
                    local tempEffectTbl = string.split(effectTbl[i], ";")
                    if allSkillTbl[tempEffectTbl[1]] and allSkillTbl[tempEffectTbl[2]] then
                        effect1 = tonumber(allSkillTbl[tempEffectTbl[1]])
                        effect2= tonumber(allSkillTbl[tempEffectTbl[2]])
                        effectValue = math.max(tonumber(effect1), tonumber(effect2))
                    elseif allSkillTbl[tempEffectTbl[1]] then
                        effectValue = tonumber(allSkillTbl[tempEffectTbl[1]])
                    end
                    effectValue = string.format('%.1f',effectValue)
                    if contentType == 1 then
                        table.insert(oneCellContentTbl, effectValue .. "%")
                        table.insert(oneCellContentTbl, (effectValue + tonumber(effectAddTbl[i])) .. "%")
                    else
                        table.insert(oneCellContentTbl, effectValue)
                        table.insert(oneCellContentTbl, (effectValue + tonumber(effectAddTbl[i])))
                    end
                    table.insert(cellContentTbl, oneCellContentTbl)
                end
                self.ui:setTableViewDataSource('tbl_skill', cellContentTbl)

            end
        end
        local itemTbl = string.split(MagicManager.m_magic_skill.k11, ";")
        self.m_itemTblAfterSort = {}
        if itemTbl and #itemTbl > 0 then
            for k,v in pairs(itemTbl) do
                local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
                if tinfo == nil then
                    return
                end
                local tempTbl = {}
                tempTbl["itemId"] = tonumber(v)
                tempTbl["itemNum"] = tinfo:call("getCNT")
                tempTbl["para"] = tonumber(tinfo:call("getPara"))
                tempTbl["extItem"] = 1
                table.insert(self.m_itemTblAfterSort, tempTbl)
            end
            
            function sortByIdAndPara(a,b)
                -- if a.itemNum > b.itemNum and a.para > b.para then
                --     return true
                -- elseif a.itemNum > b.itemNum and a.para < b.para then
                --     return false
                -- elseif a.para > b.para and a.itemNum < b.itemNum then
                --     return true
                -- elseif a.para < b.para and a.itemNum < b.itemNum then
                --     return false
                -- else 
                --     return false
                -- end
                if a.itemNum == 0 and b.itemNum == 0 then
                    if a.extItem == b.extItem then
                        --同0，升序排列
                        if a.para <= b.para then
                            return true
                        else
                            return false
                        end
                    else
                        return a.extItem < b.extItem
                    end
                elseif a.itemNum > 0 and b.itemNum == 0 then
                    return true
                elseif a.itemNum == 0 and b.itemNum > 0 then
                    return false
                else
                    if a.extItem == b.extItem then
                        --同0，降序排列
                        if a.para >= b.para then
                            return true
                        else
                            return false
                        end
                    else
                        return a.extItem < b.extItem
                    end
                end
            end

            if self.m_info.awaken > 0 then
                self.m_itemTblAfterSort = MagicManager.getLevelUpExtItem(self.m_skillId, self.m_itemTblAfterSort)
            end

            if #self.m_itemTblAfterSort > 1 then
                table.sort( self.m_itemTblAfterSort, sortByIdAndPara )
            end
            if not self.m_nowSelectedItemId then
                self.m_nowSelectedItemId = tostring(self.m_itemTblAfterSort[1].itemId)
            end

            -- 添加选定元素
            for k,v in pairs(self.m_itemTblAfterSort) do
                v.itemSelected = self.m_nowSelectedItemId
            end
            self.ui:setTableViewDataSource('tbl_Item', self.m_itemTblAfterSort)
        end
    end

    --level
    self.ui.txt_level1:setString(self.m_info.level)
    self.ui.txt_level2:setString(tonumber(self.m_info.level) + 1)
    self.ui.txt_proLevel:setString("Lv." .. self.m_info.level)

    --star
    for i=1,5 do
        if tonumber(self.m_info.star) >= i then
            self.ui.node_star:getChildByTag(i):setVisible(true)
        else
            self.ui.node_star:getChildByTag(i):setVisible(false)
        end

        if tonumber(self.m_info.star) >= i then
            self.ui.node_star2:getChildByTag(i):setVisible(true)
        else
            self.ui.node_star2:getChildByTag(i):setVisible(false)
        end
    end

    MagicManager.setAwakeLv(self.ui.m_leftAwakeNode, self.ui.m_leftAwakeBgSpr, self.ui.m_leftAwakeLvSpr, self.m_info.awaken, 0.8, false)
    MagicManager.setAwakeLv(self.ui.m_rightAwakeNode, self.ui.m_rightAwakeBgSpr, self.ui.m_rightAwakeLvSpr, self.m_info.awaken, 0.8, false)
end

function MagicSkillUpLevelPopView:onCloseButtonClick( )
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_UpLv_close"))
    self:closeSelf()
end

function MagicSkillUpLevelPopView:onLevelUpClick(  )

    -- MagicManager.upStarSkill(self.m_skillId)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_nowSelectedItemId))
    if tinfo == nil then
        return
    end
    local count = tinfo:call("getCNT")
    if count <= 0 then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_nowSelectedItemId) -- 跳转魔法屋
        PopupViewController:call("addPopupView", view)
        self:onCloseButtonClick()
    else
        local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
        local skillName = getLang(CCCommonUtilsForLua:getPropByIdGroup("magic_activation", self.m_skillId, "name"))
        local itemName = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_nowSelectedItemId, "name"))
        
        local tempContent = getLang("176468", itemName, skillName)
        local view = ToolNumSelectView:create(self.m_nowSelectedItemId, count, skillName, 5 , tempContent , "151774" , true , "magic.skill.itemSelected" , 999)
        PopupViewController:addPopupView(view)
    end
    CCSafeNotificationCenter:call("postNotification","guide_index_change", CCString:create("Magic_UpLv_ok"))
end

function MagicSkillUpLevelPopView:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.MagicSkillExpItemId then
        self.m_nowSelectedItemId = tostring(tbl.MagicSkillExpItemId)
    elseif tbl.magicSkillSelectedNum then
        --skillId, itemId, num
        MagicManager.upLevelSkill(self.m_skillId, self.m_nowSelectedItemId , tonumber(tbl.magicSkillSelectedNum))
    end
end

function MagicSkillUpLevelPopView:onEnter()
    Dprint("MagicSkillUpLevelPopView:onEnter")
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshSkillView, "magic.skill.refresh")
    registerScriptObserver(self, self.refreshClickState, "magic.skill.expItemClicked")
    registerScriptObserver(self, self.refreshClickState, "magic.skill.itemSelected")
end

function MagicSkillUpLevelPopView:onExit()
    Dprint("MagicSkillUpLevelPopView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.expItemClicked")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.itemSelected")
end

function MagicSkillUpLevelPopView:getGuideNode(key)
    if key == "Magic_UpLv_ok" then 
        return self.ui.m_nowButton
    end
    if key == "Magic_UpLv_close" then 
        return self.ui.m_closeButton
    end
    return nil
end

function MagicSkillUpLevelPopView:isAwakenLevelMax()
    local isAwakenLevelMax = true
    if CCCommonUtilsForLua:isFunOpenByKey("magic_level_max50") then
        if MagicManager.m_magic_skill.k15 then
            local maxTbl = string.split(MagicManager.m_magic_skill.k15, ";")
            if (self.m_info.awaken == 1 
                    and atoi(self.m_info.level) < atoi(maxTbl[1]))
                or (self.m_info.awaken == 2 
                    and atoi(self.m_info.level) < atoi(maxTbl[2])) then
                        isAwakenLevelMax = false
            end
        end
    end
    return isAwakenLevelMax
end

return MagicSkillUpLevelPopView