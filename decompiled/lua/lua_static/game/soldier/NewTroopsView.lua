
local guideKey = "";
local troops_roman =  {"I","II","III","IV","V","VI","VII","VIII","IX","X","XI","XII","XIII","XIV","XV","XVI","XVII","XVIII","XIX","XX", "XXI","XXII","XXIII","XXIV","XXV","XXVI","XXVII","XXVIII","XXIX","XXX"};

local ARMY = 0
local FORT = 1
local TREAT_ARMY = 2
local ArmEnumType = {
    ARM_BU = 1,
    ARM_QIANG = 2,
    ARM_RIDE = 3,
    ARM_RIDE_SHE = 4,
    ARM_GONG = 5,
    ARM_NU = 6,
    ARM_TOU_SHI_BING = 7,
    ARM_CHE = 8,
}

local MARCH_NOTIFY = "MarchNotify"
local GET_MARCH_DETAIL_UPDATE_COMMAND = "GET_MARCH_DETAIL_UPDATE_COMMAND"
local MSG_OUT_TRAP_TITLE_TOUCH = "MSG_OUT_TRAP_TITLE_TOUCH"
local MSG_TROOP_NUMS_REFRESH = "msg_troop_nums_refresh"
local Glory6Manager = require("game.Glory6.Glory6Manager")

local EXPEDITION_ADD_HOSPITALNUM = 916      -- 王国远征期间增加上限绝对值，不参与乘法计算，只加数值
local MONTH_CARD_TREAT_ADD_NUM_EFFECT = 917 --月卡增加医院伤兵上限作用号
local SA_HOSPITAL_CONTAINER_ADD = 5492 --神秘海域-海域内个人医院容量增加定值

local NewTroopsView = class("NewTroopsView", 
    function() 
        return PopupBaseView:call("create") 
    end
)

local NewTroopsCell = class("NewTroopsCell",
    function()
        return CCIFTouchNode:call("create") 
    end
)

local NewTroopsArmyTitle = class("NewTroopsArmyTitle",
    function()
        return cc.Node:create() 
    end
)

local NewTroopsMarchTitle = class("NewTroopsMarchTitle",
    function()
        return CCIFTouchNode:call("create") 
    end
)

local NewTroopsBtn = class("NewTroopsBtn",
    function()
        return cc.Node:create() 
    end
)

local NewTroopsTrapTitle = class("NewTroopsTrapTitle",
    function()
        return cc.Node:create() 
    end
)

local NewTroopsMarchCell = class("NewTroopsMarchCell",
    function()
        return cc.Node:create()
    end
)

local NewTroopsHeroSelect = class("NewTroopsHeroSelect",
    function ()
        return cc.Node:create()
    end)

----------------------------------------------
local v_type = 0    --[awen-junyu] 类型，0:普通编队  1:联盟编队
function NewTroopsView:create( _type )
    local ret = NewTroopsView.new()
    if ret:initView(_type) == false then
      return nil
    end
    return ret
end

function NewTroopsView:initView(_type)
	if self:init(true,0) == false then
      	return false
  	end
    
    v_type = _type

    self.m_marchInfo = {}
    self.m_bOpen = {}
    self.m_mainNode = nil
    self.m_guideNode1 = nil
    self.m_guideNode2 = nil
  	guideKey = ""
  	self:setHDPanelFlag(true)
  	LuaController:call("doResourceByCommonIndex", 7, true)
  	LuaController:call("doResourceByCommonIndex", 200, true)
  	LuaController:call("doResourceByCommonIndex", 202, true)
  	LuaController:call("doResourceByCommonIndex", 204, true)
  	LuaController:call("doResourceByCommonIndex", 504, true)
    CCLoadSprite:call("loadDynamicResourceByName", "diy_mass_face")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsView_lua.ccbi"
	local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:setContentSize(tmpCCB:getContentSize());

    self.m_scrollView = cc.ScrollView:create(self.m_listNode:getContentSize());
    self.m_scrollView:setDirection(kCCScrollViewDirectionVertical);
    self.m_scrollView:setContentSize(self.m_listNode:getContentSize());
    self.m_scrollView:setAnchorPoint(cc.p(0, 0));
    self.m_scrollView:setPosition(cc.p(0, 0));
    self.m_scrollView:setDelegate()
    self.m_listNode:addChild(self.m_scrollView);
    self.m_mainNode = cc.Node:create();
    self.m_scrollView:addChild(self.m_mainNode);
    if (WorldController:call("getCurrentMarchCount") > 0) then
        local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
        for k, v in pairs(marchInfo) do
            if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("uuid") ~= "" then
                local cmd = require("game.command.WorldMarchDetailUpdateCommand"):create(v:getProperty("uuid"))
                cmd:send()
            end
        end
    end

    SBFEController.getInstance():requestMyTroop()
    
    self:refreshView()
    if FunOpenController:isShow("fun_troopSetting") then
        self:setTroopSetting()
    end

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
        
    --【Awen】判断祷告礼堂是否解锁
	if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") and Glory6Manager.armyData == nil then
		local _buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
		if _buildId > 0 then
			local _buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
			Dprint("NewTroopsView:initView", FUN_BUILD_NEWARMY_IMPROVE, _buildId)
			if _buildInfo then
				local gloryUnlockType = _buildInfo:getProperty("gloryUnlockType")
				local gloryUnlockValue = _buildInfo:getProperty("gloryUnlockValue")
				local gloryUnlock = _buildInfo:getProperty("gloryUnlock")
				Dprint("NewTroopsView:initView", gloryUnlockType, gloryUnlockValue, gloryUnlock)

				--获取祷告礼堂士兵的强化信息
				if not (gloryUnlock == false and gloryUnlockType ~= "" and gloryUnlockValue ~= "") then
					local cmd = Drequire("game.command.Glory6StrengthenInfoCmd").create()
					cmd:send()
				end
			end
		end
	end
    return true;
end

function NewTroopsView:refreshView(ref)
    local dy0 = 0;
    local cury0 = self.m_scrollView:getContentSize().height;
    if (self.m_scrollView:getContentSize().height > self.m_listNode:getContentSize().height) then
        dy0 = self.m_scrollView:getContentOffset().y;
    end
    local hasMarch = false;
    
    local dy1 = self.m_scrollView:getContentOffset().y;
    local minDy1 = self.m_scrollView:minContainerOffset().y;
    
    local troops_cell_width = 180;
    local troops_cell_height = 280;
    local cellCnt = 3;
    
    local marchCellCnt = 6;
    local march_cell_width = 104;
    local march_cell_height = 170;
    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
        troops_cell_width = 340;
        troops_cell_height = 570;
        cellCnt = 4;
        
        marchCellCnt = 8;
        march_cell_width = 186;
        march_cell_height = 340;
    end
    self.m_mainNode:removeAllChildren(true);
    local cury = 0;    
    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanUp()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --army title
    local armyTitle = NewTroopsArmyTitle:create();
    armyTitle:setPosition(0, cury);
    self.m_mainNode:addChild(armyTitle);
    self.m_guideNode1 = cc.Node:create();
    self.m_guideNode1:setAnchorPoint(ccp(0, 1));
    self.m_guideNode1:setPosition(0, cury);
    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
        cury = cury - 337;
        self.m_guideNode1:setContentSize(cc.size(1536, 224));
    else
        cury = cury - 160;
        self.m_guideNode1:setContentSize(cc.size(640, 108));
    end
    self.m_mainNode:addChild(self.m_guideNode1);

    --hero,dragon,怀旧服不显示
    if not GlobalDataCtr.checkIsGreenServer() then
        local selectBtn = NewTroopsHeroSelect:create()
        selectBtn:setPosition(0,cury)
        self.m_mainNode:addChild(selectBtn)
        if CCCommonUtilsForLua:call("isIosAndroidPad") then
            cury = cury - 480
        else
            cury = cury - 200
        end
    end    

    
    --army cells map
    local armyMap = { { }, { }, { }, { } }
    local armylist = GlobalData:call("shared"):getProperty("armyList")
    local type = 0;
    for k,v in ipairs4ScatteredT(armylist) do      
        if v:getProperty("free") > 0 then
            local type = v:getProperty("armType")
            if type == ArmEnumType.ARM_BU or type == ArmEnumType.ARM_QIANG then
                table.insert(armyMap[1], 1, k)
            elseif type == ArmEnumType.ARM_RIDE or type == ArmEnumType.ARM_RIDE_SHE then
                table.insert(armyMap[2], 1, k)
            elseif type == ArmEnumType.ARM_GONG or type == ArmEnumType.ARM_NU then
                table.insert(armyMap[3], 1, k)
            elseif type == ArmEnumType.ARM_TOU_SHI_BING or type == ArmEnumType.ARM_CHE then
                table.insert(armyMap[4], 1, k)
            end
        end
    end

    local function sort(arm1, arm2)
        local army1Info = GlobalData:call("getArmyInfoById", arm1)
        local army2Info = GlobalData:call("getArmyInfoById", arm2)
        if army1Info and army2Info then
            if army2Info:getProperty("armyLevel") < army1Info:getProperty("armyLevel") then
                return true
            end
        end
        return false 
    end

    table.sort(armyMap[1], sort)
    table.sort(armyMap[2], sort)
    table.sort(armyMap[3], sort)
    table.sort(armyMap[4], sort)

    --dump(armyMap, "armyMap")
    local cellFlag = false;
    if (ArmyController:call("getTotalFree") > 0) then
        cellFlag = true;
    end
    local st0 = false;
    --for index = 1,#armyMap do
    for k,v in pairs(armyMap) do
        -- print("armyMap k,v = ",k,v)
        -- local vector = armyMap[index]
        --print("armyMap", #v)
        local vector = v
        if #vector > 0 then
            if st0  == true then
                local spr = CCLoadSprite:call("createScale9Sprite","DEC_fengexian02.png");
                spr:setOpacity(120);        
                spr:setPreferredSize(cc.size(642, 4));
                spr:setAnchorPoint(ccp(0, 1));
                spr:setPosition(ccp(-1, cury-10));
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    spr:setPreferredSize(cc.size(1540, 12));
                    spr:setPosition(ccp(-2, cury - 20));
                end
                self.m_mainNode:addChild(spr);
                cury = cury - (25 + spr:getPreferredSize().height);
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    cury = cury - 25;
                end
            end
            st0 = true;
            for i = 1, #vector do
                -- print("armyVector k,v",i,vector[i])
                local cell = NewTroopsCell:create(vector[i]);
                cell:setPosition(((i-1) % cellCnt) * troops_cell_width + 40, cury - math.floor((i-1) / cellCnt ) * troops_cell_height);
                --print("NewTroopsCell pos x,y == ",((i-1) % cellCnt) * troops_cell_width + 4,cury - math.floor((i-1) * 1.0 / cellCnt ) * troops_cell_height)
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    cell:setPosition(((i-1) % cellCnt) * troops_cell_width + 80, cury - math.floor((i-1) / cellCnt ) * troops_cell_height);
                end
                self.m_mainNode:addChild(cell);
                if cellFlag == true then
                    cellFlag = false;
                    self.m_guideNode2 = cc.Node:create();
                    self.m_guideNode2:setContentSize(cc.size(troops_cell_width, troops_cell_height));
                    self.m_guideNode2:setAnchorPoint(ccp(0, 1));
                    self.m_guideNode2:setPosition(cell:getPosition());
                    self.m_mainNode:addChild(self.m_guideNode2);
                end
            end
            cury = cury - (math.ceil(#vector * 1.0 / cellCnt)) * troops_cell_height;
        end
    end
    
    if st0 == false then
        cury = cury -70;--两大类间隔一定距离
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 70;
        end
    else
        cury = cury - 20;
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 20;
        end
    end
    
    --陷阱 title
    local trapCell = NewTroopsTrapTitle:create();
    trapCell:setPosition(ccp(0, cury));
    self.m_mainNode:addChild(trapCell);
    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
        cury = cury - 170;
    else
        cury = cury - 70;
    end
    
    --陷阱 cell
    local traps = {}
    local fortList = GlobalData:call("shared"):getProperty("fortList")
    for k,v in ipairs4ScatteredT(fortList) do
        if v:getProperty("free") > 0 then
            local tid = tonumber(k);
            local level = tid % 10;
            if traps[level] == nil then
                traps[level] = {}
            end
            table.insert(traps[level], 1, k)
        end
    end
    --traps = self:reverseFunc(traps)
    local st = false
    for k,v in pairs(traps) do
        if #v > 0 then
            if st == true then
                local spr = CCLoadSprite:call("createScale9Sprite","DEC_fengexian02.png");
                spr:setOpacity(120);
                spr:setPreferredSize(cc.size(642, 4));
                spr:setAnchorPoint(ccp(0, 1));
                spr:setPosition(ccp(-1, cury-10));
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    spr:setPreferredSize(cc.size(1540, 12));
                    spr:setPosition(ccp(-2, cury - 20));
                end
                self.m_mainNode:addChild(spr);
                cury = cury - (25 + spr:getPreferredSize().height);
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    cury = cury - 25;
                end
            end
            st = true;
            for i = 1, #v do
                local cell = NewTroopsCell:create(v[i]);
                cell:setPosition(ccp(((i-1) % cellCnt) * troops_cell_width + 40, cury - (math.floor((i-1) / cellCnt)) * troops_cell_height));
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    cell:setPosition(ccp(((i-1) % cellCnt) * troops_cell_width + 80, cury - (math.floor((i-1) / cellCnt)) * troops_cell_height));
                end
                -- print("NewTroopsCell pos index,x,y == ",i,((i-1) % cellCnt) * troops_cell_width + 4,cury - (math.floor((i-1) / cellCnt)) * troops_cell_height)
                self.m_mainNode:addChild(cell);
            end
            cury = cury - (math.ceil(#v / cellCnt)) * troops_cell_height;
        end
    end
    if st == false then
        --为了显示没有陷阱的dialog
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 120;
        else
            cury = cury - 60;
        end
    end
    
    --显示出征部队
    if (sizen(self.m_marchInfo) > 0) then
        cury = cury - 20;
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 20;
        end
        
        local label = cc.Label:create();
        label:setString(getLang("103656"));
        label:setColor(cc.c3b(184, 172, 132));
        label:setSystemFontSize(22);
        label:setAnchorPoint(cc.p(0.5, 0.5));
        label:setDimensions(0 ,0);
        label:setPositionX(320);
        label:setPositionY(cury);
        self.m_mainNode:addChild(label);
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            label:setSystemFontSize(44);
            label:setPositionX(768);
        end
        cury = cury - 20;
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 20;
        end
        
        local vec = {}
        local allTotalTroop = 0;
        for k,v in ipairs4ScatteredT(self.m_marchInfo) do
            vec[#vec + 1] = k
            allTotalTroop = allTotalTroop + tonumber(v.totalTroops)
        end

        if (allTotalTroop > 0) then
            local msg = getLang("103656");
            msg = msg.." ";
            msg = msg..CC_CMDITOA(allTotalTroop);
            label:setString(msg);
        end
        --排序
        local function sort(s1, s2)
            return atoi(self.m_marchInfo[s1].startStamp) < atoi(self.m_marchInfo[s2].startStamp) 
        end
        table.sort(vec, sort)

        for i = 1,#vec do
            --出征部队的title
            local totalTroop = tonumber(self.m_marchInfo[vec[i]].totalTroops);
            local marchTitle = NewTroopsMarchTitle:create(i - 1, totalTroop, 0, vec[i]);
            marchTitle:setPosition(0, cury);
            self.m_mainNode:addChild(marchTitle);
            
            cury = cury - 65;
            if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                cury = cury - 85;
            end
            
            if self.m_bOpen[vec[i]] then
                marchTitle:setRotate();
                local nowIdx = 0;
                local tmpMarchMap = {}
                for k,v in ipairs(self.m_marchInfo[vec[i]].soldiers) do 
                    tmpMarchMap[v.armyId] = v;
                end
                armyMap = { { }, { }, { }, { } }
                for k,v in ipairs4ScatteredT(tmpMarchMap) do
                    local id = tonumber(k)
                    local armyId = v.armyId
                    -- local type = v:getProperty("armType")
                    local type = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId, "arm"))
                    if atoi(v.count) > 0 then                   
                        if type == ArmEnumType.ARM_BU or type == ArmEnumType.ARM_QIANG then
                            table.insert(armyMap[1], 1, k)
                        elseif type == ArmEnumType.ARM_RIDE or type == ArmEnumType.ARM_RIDE_SHE then
                            table.insert(armyMap[2], 1, k)
                        elseif type == ArmEnumType.ARM_GONG or type == ArmEnumType.ARM_NU then
                            table.insert(armyMap[3], 1, k)
                        elseif type == ArmEnumType.ARM_TOU_SHI_BING or type == ArmEnumType.ARM_CHE then
                            table.insert(armyMap[4], 1, k)
                        end
                    end
                end

                local vec1 = {}
                -- print("armyMap start")
                for k,v in ipairs4ScatteredT(armyMap) do
                    for k1,v1 in ipairs4ScatteredT(v) do
                        vec1[#vec1 + 1] = v1
                        -- print("armyMap k1,v1 == ",k1,v1)
                    end
                end
                -- print("armyMap end")

                for i = 1,#vec1 do
                    local addw = 8
                    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                        addw = 24
                    end

                    local cell = NewTroopsMarchCell:create(vec1[i], tonumber(tmpMarchMap[vec1[i]].count));
                    cell:setPosition(((i-1) % marchCellCnt) * march_cell_width + addw, cury - math.floor((i-1) / marchCellCnt ) * march_cell_height);
                    self.m_mainNode:addChild(cell)
                end

                cury = cury - (math.ceil(#vec1 / marchCellCnt)) * march_cell_height;
                if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
                    cury = cury - 10;
                end

            end
        end
        cury = cury - 180;
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            cury = cury - 300;
        end
    end
    
    --上下边界固定不可拖动
    if (math.abs(cury) < self.m_listNode:getContentSize().height) then
        cury = cury - (self.m_listNode:getContentSize().height - math.abs(cury));
    end
    
    self.m_scrollView:setContentSize(cc.size(self.m_listNode:getContentSize().width, math.abs(cury)));
    -- print("m_scrollView size x,y == ",self.m_listNode:getContentSize().width,math.abs(cury))
    self.m_mainNode:setPosition(0, math.abs(cury));
    -- print("m_mainNode pos x,y == ",0,math.abs(cury))
    
    local minDy2 = self.m_scrollView:minContainerOffset().y;
    local addDy = minDy2 - minDy1;
    self.m_scrollView:setContentOffset(ccp(0, dy1 + addDy));
    -- print("m_scrollView offset == ",0,dy1 + addDy)
end

function NewTroopsView:setTroopSetting()
    -- body
      --独立出来
    if v_type == 0 then     --[awen-junyu] 0:普通编队
        --俩按钮
        --判断是否有编队功能按钮:配置 + SVIP根据等级取值
        local formationCount = GgetFormationCount()

        if formationCount > 0 and (GlobalData:call("shared"):getProperty("march_formation_switch") == 2) and ArmyController:call("getInstance"):call("getTotalArmyMan") > 0 then
            local cell = NewTroopsBtn:create(v_type);
            -- cell:setPosition(0, cury);
            self.m_troopSettingNode:addChild(cell);
            -- if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            --     cury = cury - 160;
            -- else
            --     cury = cury - 65;
            -- end
        else
            self.m_troopSettingNode:setVisible(false)
        end
    else  --[awen-junyu] 1:联盟编队，默认有两个
        local cell = NewTroopsBtn:create(v_type);
        -- cell:setPosition(0, cury);
        self.m_troopSettingNode:addChild(cell);
        -- if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
        --     cury = cury - 160;
        -- else
        --     cury = cury - 65;
        -- end
    end
end

function NewTroopsView:onEnter() 
    self:setTitleName(getLang("108724"))
    local function GetNewMarchNotify(ref) self:onGetNewMarchNotify(ref) end
    local function GetMsgMarchData(ref) self:onGetMsgMarchData(ref) end
    local function GetMsgMarchTitleTouch(ref) self:onGetMsgMarchTitleTouch(ref) end
    local function RefreshView(ref) self:refreshView(ref) end

    local handler1 = self:registerHandler(GetNewMarchNotify)
    local handler2 = self:registerHandler(GetMsgMarchData)
    local handler3 = self:registerHandler(GetMsgMarchTitleTouch)
    local handler4 = self:registerHandler(RefreshView)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, MARCH_NOTIFY);
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, GET_MARCH_DETAIL_UPDATE_COMMAND);
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_OUT_TRAP_TITLE_TOUCH);
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, MSG_TROOP_NUMS_REFRESH);
    self:refreshView();
end

function NewTroopsView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, MARCH_NOTIFY);
    CCSafeNotificationCenter:unregisterScriptObserver(self, GET_MARCH_DETAIL_UPDATE_COMMAND);
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_OUT_TRAP_TITLE_TOUCH);
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_TROOP_NUMS_REFRESH)
end

function NewTroopsView:onCleanUp()
    CCLoadSprite:call("doResourceByCommonIndex",7, false);
    CCLoadSprite:call("doResourceByCommonIndex",200, false);
    CCLoadSprite:call("doResourceByCommonIndex",202, false);
    CCLoadSprite:call("doResourceByCommonIndex",204, false);
    CCLoadSprite:call("doResourceByCommonIndex",504, false);
end

function NewTroopsView:onGetNewMarchNotify(ref)
    return;
end

function NewTroopsView:onGetMsgMarchData(ref)
    if (ref == nil) then
        return;
    end
    local dict = ref;
    if (dict == nil) then
        return;
    end
    local t_info = dictToLuaTable(dict)
    -- dump(t_info, "t_info")
    local uuid = t_info.uuid
    if (uuid ~= "") then
        self.m_marchInfo[uuid] = t_info;
        self.m_bOpen[uuid] = false;
    end
    self:refreshView(nil);
end

function NewTroopsView:onGetMsgMarchTitleTouch(ref)
    if (ref == nil) then
        return;
    end
    local cs = ref;
    if (cs == nil) then
        return;
    end
    local uuid = cs:getCString();
    if (uuid == "") then
        return;
    end
    if (self.m_bOpen[uuid] == nil) then
        return;
    end
    self.m_bOpen[uuid] = not self.m_bOpen[uuid];
    self:refreshView(nil);
end

function NewTroopsView:getGuideNode(key)
    guideKey = key

    if (key == "TrainField_1" and self.m_guideNode1) then
        return self.m_guideNode1
    end

    if (key == "TrainField_2" and self.m_guideNode2) then
        return self.m_guideNode2
    end
    -- body
end

function NewTroopsView:onTouchBegan(x, y)
    if (touchInside(self.m_guideNode1, x,y) == true) then
        return true;
    end
    if (touchInside(self.m_guideNode2, x,y) == true) then
        return true;
    end
    return false;
end

function NewTroopsView:onTouchEnded(x, y)
    if (guideKey == "TrainField_1" and self.m_guideNode1 ~= nil) then
        if(touchInside(self.m_guideNode1, x,y) == true) then
            guideKey = "";
            CCSafeNotificationCenter:call("postNotification", GUIDE_INDEX_CHANGE, CCString:create("TrainField_1"))
            return;
        end
    end
    if (guideKey == "TrainField_2" and self.m_guideNode2 ~= nil) then
        if(touchInside(self.m_guideNode2, x,y) == true) then
            guideKey = "";
            CCSafeNotificationCenter:call("postNotification", GUIDE_INDEX_CHANGE, CCString:create("TrainField_2"))
            return;
        end
    end
end
--------------------------------------------------------------------
function NewTroopsCell:create(identity,cnt)
    local ret = NewTroopsCell.new()
    if ret:initView(identity,cnt) == false then
      return nil
    end
    return ret
end

function NewTroopsCell:initView(identity,cnt)
    self.m_id = identity
    self.m_cnt = cnt or -1
    self.m_iconGrey = false
    self.m_iconNode = nil
    self.m_touchNode = nil
    self.m_numLabel = nil
    self.m_levelLabel = nil
    self:call("setLua",true)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsCell_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self.m_iconNode:removeAllChildren(true);
    self.m_levelLabel:setColor(cc.c3b(255, 255, 255));
    self.m_numLabel:setColor(cc.c3b(255, 255, 255));
    
    local armType = CCCommonUtilsForLua:getPropById(self.m_id, "arm") 
    local id = atoi(self.m_id)
    if armType ~= "101" then --(id >= 107000 and id <107400) or id==107408 or id==107410
        local info = GlobalData:call("getArmyInfoById", self.m_id)
        if info then
            local star = ArmyController:call("getInstance"):call("getStarlvById",self.m_id);
            local size = 0
            if id >= 107300 and id ~= 107408 and id ~= 107314 then
                size = 190
            elseif  id == 107214 then
                size = 200
            elseif id == 107014 then 
                size = 200
            elseif id == 107114 or id == 107314 then
                size = 200
            else
                size = 200
            end
            local icon = SoldierIconCell:call("create", info:call("getBodyIcon"), size, self.m_id,true,star,self.m_iconGrey);
             --CCCommonUtilsForLua:call("setSpriteMaxSize",icon, 170, true);
            self.m_iconNode:addChild(icon);
            self.m_numLabel:setString(tostring(info:getProperty("free")));
            local level = info:getProperty("armyLevel") + 1
            level = math.max(1, level)
            level = math.min(30, level)
            self.m_levelLabel:setString(troops_roman[level]);
        end
    else
        if GlobalData:call("shared"):getProperty("fortList")[self.m_id] ~= nil then
            local info = GlobalData:call("shared"):getProperty("fortList")[self.m_id]
            local icon = CCLoadSprite:call("createSprite",(info:call("getBodyIcon")))
            CCCommonUtilsForLua:call("setSpriteMaxSize",icon, 170, true);
            self.m_iconNode:addChild(icon);
            self.m_numLabel:setString(CC_CMDITOA(info:getProperty("free")));
            local level = id % 10 + 1;
            level = math.max(1, level)
            level = math.min(30, level)
            self.m_levelLabel:setString(troops_roman[level]);
        end
    end

    local w = self.m_numLabel:getContentSize().width * self.m_numLabel:getScaleX();
    local curscale = self.m_numLabel:getScale();
    local maxw = 100.0;
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        maxw = 200.0;
    end
    if (w > maxw) then
        local scale = maxw / w * curscale;
        self.m_numLabel:setScale(scale);
    end
    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    return true;
end

function NewTroopsCell:onEnter()
    self:call("setSwallowsTouches",false);
    -- self:call("setTouchMode",1);
    self:call("setTouchEnabled",true);
end

function NewTroopsCell:onExit()
    
end

function NewTroopsCell:onTouchBegan(x,y)
    if (touchInside(self.m_touchNode, x,y) and guideKey == "")  then
        self.touchBegin = ccp(x,y)
        return true
    end
    return false
end

function NewTroopsCell:onTouchEnded(x, y)
    local dis = ccpDistance(self.touchBegin, ccp(x,y));

    if (dis > 10) then
        return;
    end
    if(touchInside(self.m_touchNode, x,y)) then
        local m_info = GlobalData:call("getArmyInfoById", self.m_id);
        if m_info then
            local buildId = m_info:call("getBuildId");
            if (buildId ~= "") then
                local buildingId = atoi(buildId);
                -- local dictInfo = LocalController:call("shared"):call("DBXMLManager"):call("getObjectByKey",tostring(buildingId));
                -- local tmpBuild = FunBuildInfo:call("create",dictInfo);
                local open_arms = CCCommonUtilsForLua:getPropById(buildId, "open_arms") --tmpBuild:getProperty("open_arms");
                if self.m_id == "107408" then
                    open_arms = "10;107408"
                elseif self.m_id == "107412" then  --【Awen】因为此兵不能建造，不能挂到建筑上，需要特殊处理
                    open_arms = "1;107412"
                elseif m_info:call("isRemouldArms") then --改造兵
                    open_arms = "1;"..self.m_id
                else
                    if buildingId == FUN_BUILD_NEWARMY and string.find(open_arms, self.m_id) == nil then
                        -- 增加永夜兵
                        local armyGroup = require("game.army.angel.AngelArmyController").getInstance():getSpecialArmyGroup(self.m_id)
                        if armyGroup == SpecialArmyGroup.ANGEL_ARMY then
                            open_arms = CCCommonUtilsForLua:call("getPropByIdGroup","building",buildId,"angel_army")
                        elseif armyGroup == SpecialArmyGroup.NIGHT_ARMY then
                            open_arms = CCCommonUtilsForLua:call("getPropByIdGroup","building",buildId,"night_army")
                        end
                    end
                end
                if open_arms ~= "" then
                    local bid = FunBuildController:call("getInstance"):call("getMaxLvBuildByType", buildingId);
                    local m_armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms, false);
                    local lua_path = "game.soldier.SoldierInfoView"
                    if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
                        lua_path = "game.soldier.SoldierInfoView_v2025"
                   end 
                    package.loaded[lua_path] = nil
                    Drequire(lua_path)
                    local view = SoldierMoreInfoView:create(m_info,bid,m_armyIds,false);
                    PopupViewController:call("getInstance"):call("addPopupView",view);
                    return;
                end
            end
        end
    end
end
--------------------------------------------------------------------
function NewTroopsBtn:create( _type )
    local ret = NewTroopsBtn.new()
    if ret:initView(_type) == false then
      return nil
    end
    return ret
end

function NewTroopsBtn:initView( _type )
    self.m_infomationNewNode = nil
    self.m_formation1 = nil
    self.m_formation2 = nil
    self.m_formation3 = nil
    self.m_formation4 = nil
    self.m_formation5 = nil
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsBtn_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.countMax=0
    self.formationVec = {}
    self.onCilck = true
    self.m_tableInfoNode:setVisible(false)
    self.m_titleLabel:setString(getLang("4249050"))
    local _wid = self.m_titleLabel:getContentSize().width
    self.m_sprSet:setPositionX(-10 - _wid/2)
    self.m_BtnArea:setPositionX(-10 - _wid/2)
    return true;
end

function NewTroopsBtn:onEnter()
    self:refreshData()
end

function NewTroopsBtn:onExit()
end

function NewTroopsBtn:refreshData()
    local _type = v_type
    local formationVec = self.formationVec or {}
    local nodeNum = 10
    local nodeName = "m_formation"
    local formationVec = self.formationVec
    for i = 1, nodeNum do
        formationVec[#formationVec + 1] = self[nodeName..i]
        self[nodeName..i]:setVisible(false)
    end
    if _type == 0 then  --[awen-junyu] 普通编队
        --判断是否有编队功能按钮:15本两个,SVIP根据等级取值
        local formationCount = 0
        local LvLimit = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","form_into_columns","k1"))
        local baseNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","form_into_columns","k2"))
        LvLimit = LvLimit == 0 and 15 or LvLimit
        baseNum = baseNum == 0 and 2 or baseNum

        if FunBuildController:call("getInstance"):call("getMainCityLv") >= LvLimit  then
            formationCount = formationCount + baseNum
        end
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo");
        local svipLv = playerInfo:getProperty("SVIPLevel");
        if VipUtil:call("isSVIP") and svipLv > 0 and playerInfo:getProperty("vipEndTime") > GlobalData:call("shared"):call("getWorldTime") then
            local itemID = 7010+svipLv-1;
            Dprint("itemID", itemID)
            local value = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(itemID), "troop"));
            if (value > 0) then
                formationCount = formationCount + value;
            end
        end
        local limit = 5
        if CCCommonUtilsForLua:isFunOpenByKey("columns_switch_34") then
            -- 这个配置好像不用了
            limit = 10
        end
        if (formationCount > limit) then--目前最多可以有十个编队
            formationCount = limit;
        end
        --第6个预设编队
        local newNum = CCCommonUtilsForLua:call("getEffectValueByNum", EffectType.AddNewTroop)
        limit = limit+newNum
        formationCount = formationCount+newNum

        if (formationCount > 0 and GlobalData:call("shared"):getProperty("march_formation_switch") == 2) then
            self.m_infomationNewNode:setVisible(true);
            for i = 1 , formationCount do
                formationVec[i]:setVisible(true);
                self.countMax = i

                local name = TroopsController:call("getFormatNameByIndex",i)
                if name=="" then
                    name = getLang("103699",tostring(i))
                    -- self["m_numLabel"..i]:setPositionX(0)
                end
                self["m_numLabel"..i]:setString(name)

                local picIdx = TroopsController:call("getFormatPicByIndex", i)
                local sprName = 'chuzheng_icon'
                if not string.isNilOrEmpty(picIdx) then
                    sprName = string.join('', sprName, picIdx, '.png')
                end
                local picFrame = utils.getSafeSpriteFrame(sprName, "chuzheng_icon0.png")
                if picFrame then
                    self['m_spr'..i]:setScale(0.4)
                    self['m_spr'..i]:setSpriteFrame(picFrame)
                end
            end
            if formationCount < limit then
                formationVec[formationCount+1]:setVisible(true)
                local sprName = "m_spr"..(formationCount+1)
                self[sprName]:setVisible(false)
                local spr = CCLoadSprite:call("createSprite","ICON_suo01.png")
                spr:setScale(0.5)
                spr:setPosition(self[sprName]:getPosition())
                formationVec[formationCount+1]:addChild(spr)
                self["m_numLabel"..(formationCount+1)]:setString(getLang("165135"))
            end
        else 
            self.m_infomationNewNode:setVisible(false);
        end
    else   --[awen-junyu] 联盟编队
        self.m_infomationNewNode:setVisible(true)
        local lockNum = 2 --目前联盟编队数，写死，不走配置？
        for i = 1 , lockNum do
            formationVec[i]:setVisible(true);
            self.countMax = i
            local name = getLang("103699",tostring(i))
            self["m_numLabel"..i]:setString(name)

            local picIdx = TroopsController:call("getFormatPicByIndex", 100 + i)
            local sprName = 'chuzheng_icon'
            if not string.isNilOrEmpty(picIdx) then
                sprName = string.join('', sprName, picIdx, '.png')
            end
            local picFrame = utils.getSafeSpriteFrame(sprName, "chuzheng_icon0.png")
            if picFrame then
                self['m_spr'..i]:setScale(0.4)
                self['m_spr'..i]:setSpriteFrame(picFrame)
            end
        end               
    end
end

function NewTroopsBtn:onShowMenuClick()
    if FunOpenController:isUnlock("fun_troopSetting", true) then
        if self.onCilck then
            self.onCilck = false
            self.m_tableInfoNode:setVisible(true)
        else
            self.onCilck = true
            self.m_tableInfoNode:setVisible(false)
        end
    end
end

function NewTroopsBtn:onFormation1Click(pSender, event)
    if self.countMax >= 1 then
        self:onShowMenuClick()
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        -- [awen-junyu] 联盟编队第一对索引：101
        dict:setObject(CCString:create(v_type == 0 and "1" or "101"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)        
    end
end

function NewTroopsBtn:onFormation2Click(pSender, event)
    if self.countMax >= 2 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        -- [awen-junyu] 联盟编队第一对索引：102
        dict:setObject(CCString:create(v_type == 0 and "2" or "102"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)        
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation3Click(pSender, event)
    if self.countMax >= 3 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("3"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation4Click(pSender, event)
    if self.countMax >= 4 then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("4"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation5Click(pSender, event)
    if self.countMax >= 5 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("5"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation6Click(pSender, event)
    if self.countMax >= 6 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("6"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation7Click(pSender, event)
    if self.countMax >= 7 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("7"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation8Click(pSender, event)
    if self.countMax >= 8 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("8"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation9Click(pSender, event)
    if self.countMax >= 9 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("9"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end

function NewTroopsBtn:onFormation10Click(pSender, event)
    if self.countMax >= 10 then       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create("10"), "index")
        LuaController:call("openPopViewInLua", dict)
    else
        local vipView = Drequire("game.Vip.VipDetailView"):create()
        PopupViewController:addPopupInView(vipView)
    end
    self:onShowMenuClick()
end
--------------------------------------------------------------------

function NewTroopsArmyTitle:create()
    local ret = NewTroopsArmyTitle.new()
    if ret:initView() == false then
      return nil
    end
    return ret
end

function NewTroopsArmyTitle:initView()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsArmyTitle_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    local dw = 10;
    if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
        dw = 20;
    end

    self.m_armyLabel:setString(getLang("102149"));--102149=部队总数
    self.m_armyLabel:setColor(cc.c3b(147, 147, 147));
    self.m_armyNum:setString(CC_CMDITOA(ArmyController:call("getInstance"):call("getTotalArmyMan")));
    -- self.m_armyNum:setPositionX(self.m_armyLabel:getPositionX() + self.m_armyLabel:getContentSize().width * self.m_armyLabel:getOriginScaleX() + dw);
    self.m_armyNum:setPositionX(self.m_armyLabel:getPositionX() + self.m_armyLabel:getContentSize().width * self.m_armyLabel:getScaleX() + dw);
    self.m_armyNum:setColor(cc.c3b(160, 177, 202));
    
    self.m_marchLabel:setString(getLang("102141"));--102141=行军总计
    local maxMarchNum = WorldController:call("getInstance"):call("getMaxMarchCount");
    local nowMarchNum = maxMarchNum - WorldController:call("getInstance"):call("getCurrentMarchCount");
    nowMarchNum = math.max(0, nowMarchNum);
    self.m_marchNum:setString(string.format("%d/%d", nowMarchNum, maxMarchNum));
    self.m_marchNum:setPositionX(self.m_marchLabel:getPositionX() + self.m_marchLabel:getContentSize().width * self.m_marchLabel:getScaleX() + dw);
    self.m_marchLabel:setColor(cc.c3b(147, 147, 147));
    self.m_marchNum:setColor(cc.c3b(147, 147, 147));

    self.m_foodSpdLabel:setString(getLang("102125"));--102125=总粮食消耗
    local upKeep = ArmyController:call("getInstance"):call("getTotalUpKeep");
    self.m_foodSpd:setString(string.format("%s/h", CC_ITOA_K(upKeep)));
    self.m_foodSpd:setPositionX(self.m_foodSpdLabel:getPositionX() + self.m_foodSpdLabel:getContentSize().width * self.m_foodSpdLabel:getScaleX() + dw);
    self.m_foodSpdLabel:setColor(cc.c3b(147, 147, 147));
    self.m_foodSpd:setColor(cc.c3b(147, 147, 147));
    
    self.m_woundedLabel:setString(getLang("102186"));--102186=伤兵数
    local deadNum = 0;
    local treatList = GlobalData:call("shared"):getProperty("treatList")
    for k,v in pairs(treatList) do
        deadNum = deadNum + v:getProperty("dead") + v:getProperty("heal")
    end

    local treateMax = ArmyController:call("getInstance"):call("getMaxNumByType",TREAT_ARMY);
    local st = ActivityController:call("isInNewThroneBattle")
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_BATTLE_FIELD or serverType == ServerType.SERVER_DRAGON_BATTLE 
        or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL or st then
        if st then
            WorldController:call("getInstance"):setProperty("dragonPlayoffHospitalAddition",ActivityController:call("getHealEff"))
        end

        local playOffTreateAdd = WorldController:call("getInstance"):getProperty("dragonPlayoffHospitalAddition")
        local worldCupTreatAdd = WorldController:call("getInstance"):getProperty("worldcupHospitalAdditionNum")
        if (playOffTreateAdd>0 or worldCupTreatAdd>0) then
            if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                treateMax = treateMax + worldCupTreatAdd
            else
                treateMax = (treateMax * playOffTreateAdd) / 100
            end
            if st then
                treateMax = treateMax + CCCommonUtilsForLua:call("getEffectValueByNum", EXPEDITION_ADD_HOSPITALNUM)
            end
        end
    else
        treateMax = treateMax + ArmyController:call('getInstance'):call("getHospitalLimit")
    end
    --月卡增加医院伤兵上限作用号
    treateMax = treateMax + CCCommonUtilsForLua:call("getEffectValueByNum", MONTH_CARD_TREAT_ADD_NUM_EFFECT) + CCCommonUtilsForLua:call("getEffectValueByNum", SA_HOSPITAL_CONTAINER_ADD)
    self.m_woundedNum:setString(string.format("%s/%s", CC_CMDITOA(deadNum), CC_CMDITOA(treateMax)));
    self.m_woundedNum:setPositionX(self.m_woundedLabel:getPositionX() + self.m_woundedLabel:getContentSize().width * self.m_woundedLabel:getScaleX() + dw);
    self.m_woundedLabel:setColor(cc.c3b(147, 147, 147));
    self.m_woundedNum:setColor(cc.c3b(147, 147, 147));
        
    local weakMsg = require("game.Glory6.Glory6Manager").getArmyWeakMsg()
    self.m_weakLabel:setString(weakMsg)
    self.m_weakLabel:setColor(cc.c3b(147, 147, 147))

    local curLimitSoldier = ArmyController:call("getInstance"):call("getCurLimitSoilder")
    local maxLimitSoldier = ArmyController:call("getInstance"):call("getMaxLimitSoilder")
    self.m_maxLimitLabel:setString(getLang("175835",CC_ITOA_K(curLimitSoldier).."/"..CC_ITOA_K(maxLimitSoldier)))

    if (ArmyController:call("getTotalFree") > 0) then
        local ms = getLang("103694");
        ms = ms .. " ";
        ms = ms .. CC_CMDITOA(ArmyController:call("getTotalFree"));
        self.m_myTroopLabel:setString(ms);
    else
        self.m_myTroopLabel:setString(getLang("103695"));
    end
    
    self.m_myTroopLabel:setColor(cc.c3b(184, 172, 132));
    
    if( CCCommonUtilsForLua:call("isFlip") )then
        self.m_armyNum:setPositionX(self.m_armyLabel:getPositionX() - self.m_armyLabel:getContentSize().width * self.m_armyLabel:getOriginScaleX() - dw);
        self.m_marchNum:setPositionX(self.m_marchLabel:getPositionX() - self.m_marchLabel:getContentSize().width * self.m_marchLabel:getOriginScaleX() - dw);
        self.m_foodSpd:setPositionX(self.m_foodSpdLabel:getPositionX() - self.m_foodSpdLabel:getContentSize().width * self.m_foodSpdLabel:getOriginScaleX() - dw);
        self.m_woundedNum:setPositionX(self.m_woundedLabel:getPositionX() - self.m_woundedLabel:getContentSize().width * self.m_woundedLabel:getOriginScaleX() - dw);
    end
    
    return true;
end
--------------------------------------------------------------------
function NewTroopsTrapTitle:create()
    local ret = NewTroopsTrapTitle.new()
    if ret:initView() == false then
      return nil
    end
    return ret
end

function NewTroopsTrapTitle:initView()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsTrapTitle_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self.m_trapLabel:setString(getLang("102185"));
    local msg = CC_CMDITOA(ArmyController:call("getInstance"):call("getTotalFortNum")) .. "/" .. CC_CMDITOA( ArmyController:call("getInstance"):call("getMaxNumByType",FORT));
    self.m_trapNum:setString(msg);
    local dw = 10;
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dw = 20;
    end
    self.m_trapNum:setPositionX(self.m_trapLabel:getPositionX() + self.m_trapLabel:getContentSize().width * self.m_trapLabel:getScaleX() + dw);
    if( CCCommonUtilsForLua:call("isFlip")) then
          self.m_trapNum:setPositionX(self.m_trapLabel:getPositionX() - self.m_trapLabel:getContentSize().width * self.m_trapLabel:getScaleX() - dw);
    end
    
    self.m_trapLabel:setColor(cc.c3b(147, 147, 147));
    self.m_trapNum:setColor(cc.c3b(147, 147, 147));
    self.m_tipLabel:setColor(cc.c3b(147, 147, 147));
    if (ArmyController:call("getInstance"):call("getTotalFortNum") <= 0) then
        self.m_tipLabel:setString(getLang("103696"));
    else
        self.m_tipLabel:setString("");
    end
    return true;
end

--------------------------------------------------------------------
function NewTroopsMarchTitle:create(idx, num, state, marchUid)
    local ret = NewTroopsMarchTitle.new()
    if ret:initView(idx, num, state, marchUid) == false then
        return nil
    end
    return ret
end

function NewTroopsMarchTitle:initView(idx, num, state, marchUid)
    self.m_idx = idx
    self.m_num = num
    self.m_state = state
    self.m_marchUid = marchUid
    self:call("setLua",true)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsMarchTitle_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self.m_trapLabel:setColor(cc.c3b(147, 147, 147));
    self.m_trapNum:setColor(cc.c3b(147, 147, 147));
    self.m_trapLabel:setString(_lang_1("103657", tostring(self.m_idx + 1)));
    self.m_trapNum:setString(CC_CMDITOA(self.m_num));
    self.m_stateLabel:setString("");
    local queueType = -1;
    for k,v in pairs(GlobalData:call("shared"):getProperty("allQueuesInfo")) do
        if v:getProperty("uuid") == self.m_marchUid then
            queueType = v:getProperty("type")
            break
        end
    end
    local temp = "";
    if queueType == QueueType.TYPE_MARCH then
        temp = getLang("115351")
    elseif queueType == QueueType.TYPE_OCCUPY_RESOURCE then
        temp = getLang("108735");            
    elseif queueType == QueueType.TYPE_OCCUPY_MAZE then
        temp = getLang("108736");
    elseif queueType == QueueType.TYPE_OCCUPY_CAMP then
        temp = getLang("108737");
    elseif queueType == QueueType.TYPE_ARMY_MASS then 
        temp = getLang("115136");
    elseif queueType == QueueType.TYPE_OCCUPY_DEFENSOR then
        temp = getLang("115346")
    elseif queueType == QueueType.TYPE_OCCUPY_ALLIANCE then 
        temp = getLang("115346");
    elseif queueType == QueueType.TYPE_STATION_TERRITORY then 
        temp = getLang("115346");      
    elseif queueType == QueueType.TYPE_DESTROY_TERRITORY then
        temp = getLang("115347");
    elseif queueType == QueueType.TYPE_BUILDING_TERRITORY then 
        temp = getLang("115305");
    elseif queueType == QueueType.TYPE_REPAIR_TERRITORY then 
        temp = getLang("115305");
    elseif queueType == QueueType.TYPE_OCCUPY_TERRITORY_RESOURCE then 
        temp = getLang("108735");
    elseif queueType == QueueType.TYPE_OCCUPY_SKY_BUILD then 
        temp = getLang("115346");
    elseif queueType == QueueType.TYPE_DESTROY_SKY_BUILD then 
        temp = getLang("115347");
    else
        temp = getLang("115351");
    end

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then

        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    return true;
end

function NewTroopsMarchTitle:onEnter()
    self:call("setTouchEnabled",true);
    self:call("setSwallowsTouches",false);
end

function NewTroopsMarchTitle:onExit()
    
end

function NewTroopsMarchTitle:onTouchBegan(x,y)
    if (touchInside(self.m_touchNode, x,y)) then
        self.touchBegin = ccp(x,y)
        return true;
    else
        self.touchBegin = nil
    end
    return false;
end

function NewTroopsMarchTitle:onTouchEnded(x,y)
    if self.touchBegin == nil then return end
    local dis = ccpDistance(self.touchBegin, ccp(x,y));
    if (dis > 10) then return end

    local marchUid = self.m_marchUid
    CCSafeNotificationCenter:call("postNotification", MSG_OUT_TRAP_TITLE_TOUCH, CCString:create(marchUid))
end

function NewTroopsMarchTitle:setRotate()
    self.m_arrow:setRotation(90);
end
--------------------------------------------------------------------
function NewTroopsMarchCell:create(armyId,num)
    local ret = NewTroopsMarchCell.new()
    if ret:initView(armyId,num) == false then
        return nil
    end
    return ret
end

function NewTroopsMarchCell:initView(armyId,num)
    self.m_armyId = armyId
    self.m_num = num
    CCLoadSprite:call("doResourceByCommonIndex",204, true);
    local function onNodeEvent( event )
        if event == "cleanup" then
            CCLoadSprite:call("doResourceByCommonIndex",204, false);
        end
    end
    self:registerScriptHandler(onNodeEvent)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsMarchCell_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self.m_iconNode:removeAllChildren();
    local info = GlobalData:call("getArmyInfoById", self.m_armyId);
    --local icon = CCLoadSprite:call("createSprite",info:call("getHeadIcon"));

    local icon = SoldierIconCell:call("create", info:call("getHeadIcon"), 128,self.m_armyId,true)

    self.m_iconNode:addChild(icon);
    self.m_numLabel:setColor(cc.c3b(147, 147, 147));
    self.m_numLabel:setString(CC_CMDITOA(num));
    self.m_levelLabel:setColor(cc.c3b(147, 147, 147));

    local level = info:getProperty("armyLevel") + 1
    level = math.max(1, level)
    level = math.min(30, level)
    self.m_levelLabel:setString(troops_roman[level])

    return true;
end
--------------------------------------------------------------------
function NewTroopsHeroSelect:create()
    local ret = NewTroopsHeroSelect.new()
    if ret:initView() == false then
        return nil
    end
    return ret
end

function NewTroopsHeroSelect:initView()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "NewTroopsHeroSelect_lua.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:refreshView()
    return true
end

function NewTroopsHeroSelect:refreshView( )
    local heroId
    if CCCommonUtilsForLua:isFunOpenByKey("general_official") then 
        local heroOfficeTbl = HeroManager:getHeroOfficeInfo()
        if heroOfficeTbl then
            for k,v in pairs(heroOfficeTbl) do
                if v.id and tonumber(v.id) == 53833 and v.master and v.master ~= "" then -- 护卫骑士 城门显示 
                    heroId = v.master
                    break
                end
            end
        end
    end
    
    if heroId ~= nil then
        local picName = HeroManager.getHeroHeadPicName(heroId)
        local spr = CCLoadSprite:call("createSprite",picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, false)
        self.m_sprNode1:addChild(spr)
        self.m_heroSpr:setVisible(false)

        local name =  CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", heroId, "name")
        self.m_name1:setString(getLang(name))
    else
        self.m_heroSpr:setVisible(true)
        self.m_name1:setString(getLang("137781"))
    end

    local dragonId
    local uuidTbl = DragonController:call("getDragonTotalUuid")
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil then
            local flag = tonumber(dragonInfo:call("getUseFlag"))
            if flag == 1 then
                dragonId = dragonInfo:call("getBaseId")
                break
            end
        end
    end
    if dragonId then
        local picName = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonId, "head_icon")..".png"
        local spr = CCLoadSprite:call("createSprite",picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, false)
        self.m_sprNode2:addChild(spr)
        self.m_dragonSpr:setVisible(false)
        local name =  CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonId, "name")
        self.m_name2:setString(getLang(name))
    else
        self.m_name2:setString(getLang("137781"))
        self.m_dragonSpr:setVisible(true)
    end

end

function NewTroopsHeroSelect:onClickHero(pSender, event)
    local view = Drequire("game.hero.NewHeroGarrison.HeroGarrisonView_new"):create()
    PopupViewController:call("addPopupInView",view)
end

function NewTroopsHeroSelect:onClickDragon(pSender, event)
    --刷新
    local prlvPath = "game.NewDragon.NewDragon_V2.DragonGarrisonView"

    if CCCommonUtilsForLua:isFunOpenByKey("double_dragon_garrison") then 
        prlvPath = "game.NewDragon.NewDragon_V2.DoubleDragonGarrisonView"
    end
    
    local view = Drequire(prlvPath)
    PopupViewController:call("addPopupInView", view:create())
end

function NewTroopsHeroSelect:onEnter( )
    local function refresh()
        self:refreshView()
    end
    local handler = self:registerHandler(refresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.NewTroopsHeroSelect.refresh")
end

function NewTroopsHeroSelect:onExit( )
    CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.NewTroopsHeroSelect.refresh")
end

return NewTroopsView
