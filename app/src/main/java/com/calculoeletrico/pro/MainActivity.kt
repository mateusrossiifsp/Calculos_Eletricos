package com.calculoeletrico.pro

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.calculoeletrico.pro.navigation.Screen
import com.calculoeletrico.pro.ui.screens.HomeScreen
import com.calculoeletrico.pro.ui.screens.ModulesScreen
import com.calculoeletrico.pro.ui.screens.StoreScreen
import com.calculoeletrico.pro.ui.theme.CalculoEletricoProTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            CalculoEletricoProTheme {
                AppNavHost()
            }
        }
    }
}

@Composable
fun AppNavHost() {
    val navController: NavHostController = rememberNavController()

    NavHost(
        navController = navController,
        startDestination = Screen.Home.route
    ) {
        composable(Screen.Home.route) { HomeScreen(navController = navController) }
        composable(Screen.Modules.route) { ModulesScreen(navController = navController) }
        composable(Screen.Store.route) { StoreScreen(navController = navController) }
    }
}