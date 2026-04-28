package com.calculoeletrico.pro.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavController
import com.calculoeletrico.pro.navigation.Screen

@Composable
fun ModulesScreen(navController: NavController) {
    val dummyModules = listOf(
        "Lei de Ohm" to Screen.OhmsLaw.route,
        "Outro Módulo" to "#"
    )

    Scaffold(
        topBar = {
            TopAppBar(title = { Text("Módulos") })
        }
    ) {
        LazyColumn(modifier = Modifier.padding(it)) {
            items(dummyModules) { module ->
                ModuleCard(module.first) {
                    navController.navigate(module.second)
                }
            }
        }
    }
}

@Composable
fun ModuleCard(title: String, onClick: () -> Unit) {
    Card(
        onClick = onClick,
        modifier = Modifier
            .fillMaxWidth()
            .padding(8.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(title, style = MaterialTheme.typography.titleMedium)
            Text("Clique para abrir", style = MaterialTheme.typography.bodySmall)
        }
    }
}