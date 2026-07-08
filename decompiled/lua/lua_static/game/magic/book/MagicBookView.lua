--[[
    魔典界面
]]
local MagicManager = require("game.magic.MagicManager")

MagicBookView = class("MagicBookView", function()
    return PopupBaseView:create()
end)
MagicBookView.__index = MagicBookView

local MagicBookTitleTag = {
    Bing = 0,       -- 冰
    Huo = 1,      -- 火
    Feng = 2,       -- 风
    Guang = 3,       -- 光
    An = 4,       -- 暗
}

local MagicBookTitleNameTag = {
    [0] = "176421", 
    [1] = "176422",
    [2] = "176423",
    [3] = "176424",
    [4] = "176425",
}

local MagicBookTitleIconTag = {
    [0] = "icon_magic_bing.png", 
    [1] = "icon_magic_huo.png",
    [2] = "icon_magic_guang.png",
    [3] = "icon_magic_an.png",
    [4] = "icon_magic_feng.png",
}

local MagicBookJumpTag = {
    Goods = 0,       -- 背包
    Atlas = 1,      -- 图鉴
    Wear = 2,       -- 佩戴
}
------------------------------------------ MagicBookView：主界面 Start --------------------------------------------
function MagicBookView:create()
    local view = MagicBookView.new()
    Drequire("game.magic.book.MagicBookView_ui"):create(view, 5)

    if view:initView() == false then
        return nil
    end
    return view
end


function MagicBookView:refreshSkillViewData(  )
    Dprint("MagicBookView:refreshSkillViewData")
    self.m_selectedSkillTbl = {}
    for k,v in pairs(MagicManager.m_skillTbl) do
        if self.m_selectedIndex == tonumber(v.type) - 1 then
            table.insert(self.m_selectedSkillTbl, v)
        end
    end
    function sortById(a,b)
        return tonumber(a.skillBaseId) < tonumber(b.skillBaseId)
    end
    table.sort( self.m_selectedSkillTbl, sortById )
    
    self.m_doubleCellTbl = {}
    for i=1,#self.m_selectedSkillTbl do
        local tempIndex = math.ceil(i / 2)
        if not self.m_doubleCellTbl[tempIndex] then
            self.m_doubleCellTbl[tempIndex] = {}
            self.m_doubleCellTbl[tempIndex].parent = self.ui.tbl_skill
            self.m_doubleCellTbl[tempIndex].data = {}
        end
        table.insert(self.m_doubleCellTbl[tempIndex].data, self.m_selectedSkillTbl[i])
    end
    self.ui:setTableViewDataSource('tbl_skill', self.m_doubleCellTbl)    

    self.m_titleBtn = {{1}, {1}, {1}, {1}, {1}}
    self.ui:setTableViewDataSource('tbl_titleBtn', self.m_titleBtn)
    self.ui.tbl_titleBtn:setTouchEnabled(false)-- 添加技能类型，修改此处，改为可滑动
    self.ui.tbl_titleBtn:setZOrder(-999) 
    self.ui.tbl_skill:setTouchEnabled(false)
    self.ui.tbl_skill:setTouchEnabled(true)
end

function MagicBookView:initView()
    Dprint("MagicBookView:initView")
	if FunOpenController:isUnlock("fun_magicBook", true) == false then
		return false
	end

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_isFirstIn = true

    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "magic_face")
    
    self.ui.m_contentTxt:setString(getLang("176420"))
    self.ui.m_titleTabTxt:setString(getLang("176421"))
    self.ui.m_labelList:setString(getLang("176403"))

    self.ui.node_bg:setZOrder(-1000)
    self.m_jump = {{1}, {1}, {1}}
    self.ui:setTableViewDataSource('tbl_jump', self.m_jump)
    self.ui.tbl_jump:setTouchEnabled(false)-- 添加跳转类型，修改此处，改为可滑动

    self.m_nowTitleTag = MagicBookTitleTag.Bing
    self.m_selectedIndex = MagicBookTitleTag.Bing

    --请求研习数据
    MagicManager.getSkillInfoFromServer()

    return true
end

-- 刷新界面
function MagicBookView:titleClickedCB(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.MagicBookTitleTag then
        local buttonTab = tonumber(tbl.MagicBookTitleTag)
        self.ui.m_titleTabTxt:setString(getLang(MagicBookTitleNameTag[buttonTab]))
        local frame = CCLoadSprite:call("getSF", MagicBookTitleIconTag[buttonTab])
        if frame then
            self.ui.m_iconSprite:setSpriteFrame(frame)
        end
        self.m_selectedIndex = buttonTab
        self:refreshSkillViewData()
    elseif tbl.MagicBookJumpTag then
        if tonumber(tbl.MagicBookJumpTag) == MagicBookJumpTag.Goods then
        elseif tonumber(tbl.MagicBookJumpTag) == MagicBookJumpTag.Atlas then
        elseif tonumber(tbl.MagicBookJumpTag) == MagicBookJumpTag.Wear then
            local view = Drequire("game.magic.wear.MagicWearView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

function MagicBookView:resetPropertyContent(  )
    local content = ""
    -- <ItemSpec id="191000" description="171054" effect="1011;1012"/>
    for k,v in ipairs(MagicManager.m_magicDetailsSortTbl) do
        local effeTbl = string.split(v.effect, ";")
        local effectShowNum = 0
        local effectMax = 0
        for c,d in pairs(effeTbl) do
            if MagicManager.m_EffectTbl[tonumber(d)] then
                effectShowNum = math.max(effectShowNum, MagicManager.m_EffectTbl[tonumber(d)])
            end
            if MagicManager.m_sumDetailTbl[tonumber(d)] then
                effectMax = math.max(effectMax, MagicManager.getMaxSumEffectValue(d))
            end
        end
        effectShowNum = string.format('%.1f',effectShowNum)
        effectMax = string.format('%.1f',effectMax)
        content = content .. getLang(v.description) .. "+" .. effectShowNum
        if tonumber(v.type) == 1 then
            content = content .. "% (max: " .. effectMax .. "%)" .. "\n"
        else
            content = content .. " (max: " .. effectMax .. ")" .. "\n"
        end
    end
    return content
end

function MagicBookView:onInfoButtonClick(  )
    local tbl = {}
    tbl["content"] = self:resetPropertyContent()
    tbl["title"] = getLang("176462")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
end

function MagicBookView:onClickDrawList(  )
    local view = Drequire("game.magic.LuckDraw.MagicLuckDrawView"):create()
    PopupViewController:addPopupInView(view)
end

function MagicBookView:onClickBtnBack()
    PopupViewController:call("removeAllPopupView")
end

function MagicBookView:skillCellCB(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.skillBaseId then
        local view = Drequire("game.magic.skill.MagicSkillView"):create(tbl.skillBaseId)
        PopupViewController:addPopupInView(view)
    end
end

function MagicBookView:onEnter()
    Dprint("MagicBookView:onEnter")
    self.ui.m_labelTitle:setString(getLang("176404"))
    registerScriptObserver(self, self.refreshSkillViewData, "magic.skill.refresh")
    registerScriptObserver(self, self.titleClickedCB, "magic.book.titleClicked")
    registerScriptObserver(self, self.skillCellCB, "magic.book.skillCellClicked")
    registerScriptObserver(self, self.titleClickedCB, "magic.book.jumpClicked")
    if self.m_isFirstIn then
        self.m_isFirstIn = false
    else
        self:refreshSkillViewData()
    end
end

function MagicBookView:onExit()
    Dprint("MagicBookView:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.refresh")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.book.titleClicked")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.book.skillCellClicked")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.book.jumpClicked")
end
function MagicBookView:getGuideNode(key)
    if key == "Magic_Book_bag" then -- 背包
        return self.ui.m_guideNode1
    elseif key == "Magic_Book_index" then -- 图册
        return self.ui.m_guideNode2    
    elseif key == "Magic_Book_wear" then -- 佩戴
        return self.ui.m_guideNode3
    end
end
return MagicBookView